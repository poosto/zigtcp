// https://docs.kernel.org/networking/packet_mmap.html
// https://man7.org/linux/man-pages/man7/raw.7.html

const Socket = @This();

const std = @import("std");
const builtin = @import("builtin");

const Io = std.Io;

const default_name = "tun0";

io: Io,
file: Io.File,

pub fn init(io: Io, name: ?[]const u8) !Socket {
    if (builtin.os.tag == .windows or builtin.os.tag == .wasi) {
        @compileError("Incompatible OS, ioctl not supported");
    }

    // TODO: support BSD, etc.
    // requires specific TUN config (linux's setup isn't shared)
    // BSD's ABI stabilizes libc, NOT raw syscall numbers,
    // so we'll need to use std.c rather than std.os and link libc.
    if (builtin.os.tag != .linux) {
        @compileError("Only Linux supported as of now");
    }

    const linux = std.os.linux;
    const c = @cImport({
        @cInclude("sys/ioctl.h");
        @cInclude("linux/if_tun.h");
    });

    const tun_name = name orelse default_name;

    // - 1 for null terminator
    if (tun_name.len > linux.IFNAMESIZE - 1) {
        return error.NameTooLong;
    }

    // TUN is a clone device, so it doesn't get a unique dentry per TUN interface.
    // The interface is assigned via ioctl.
    // https://docs.kernel.org/networking/tuntap.html
    const file = try Io.Dir.openFileAbsolute(io, "/dev/net/tun", .{ .mode = .read_write });
    errdefer file.close(io);

    var ifr = std.mem.zeroes(linux.ifreq);

    // Cast C-ints (32-bit signed from #define) explicitly to u16 flags
    ifr.ifru.flags = @bitCast(@as(u16, c.IFF_TUN | c.IFF_NO_PI));

    // memcpy src size must equal dst size
    @memcpy(ifr.ifrn.name[0..tun_name.len], tun_name);

    const result = linux.errno(linux.ioctl(file.handle, c.TUNSETIFF, @intFromPtr(&ifr)));
    if (result != .SUCCESS) {
        return error.IoctlFailed;
    }

    return Socket{ .io = io, .file = file };
}

pub fn close(self: *Socket) void {
    self.file.close(self.io);
    self.* = undefined;
}

pub fn accept(self: *Socket) !void {
    while (true) {
        var buf: [1]u8 = undefined;
        // var reader = self.file.readerStreaming(self.io, &buf);
        // try reader.interface.readSliceAll(&buf);
        // std.debug.print("{any}\n", .{buf});

        const bytes_read = try self.file.readStreaming(self.io, &.{&buf});
        if (bytes_read == 0) {
            return error.NoBytesRead;
        }

        const ihl = buf[0] & 0b1111;
        const version_number = buf[0] >> 4;

        std.debug.print("vnum={}, ihl={}\n", .{ version_number, ihl });
    }
}

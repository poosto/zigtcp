// https://docs.kernel.org/networking/packet_mmap.html
// https://man7.org/linux/man-pages/man7/raw.7.html

const Socket = @This();

const std = @import("std");
const builtin = @import("builtin");

const Io = std.Io;

io: Io,

pub fn init(io: Io) !Socket {
    if (builtin.os.tag == .windows or builtin.os.tag == .wasi) {
        @compileError("Incompatible OS, ioctl not supported");
    }

    // TODO: support BSD, etc.
    // requires specific TUN config (linux's setup isn't shared)
    if (builtin.os.tag != .linux) {
        @compileError("Only Linux supported as of now");
    }

    const linux = std.os.linux;

    // TUN is a clone device, so it doesn't get a unique dentry per TUN interface.
    // The interface is assigned via ioctl.
    _ = try Io.Dir.openFileAbsolute(io, "/dev/net/tun", .{ .mode = .read_write });

    const TUNSETIFF = linux.IOCTL.IOW('T', 202, c_int);
    _ = &TUNSETIFF; // TODO: delete
    // linux.ioctl(file.handle, TUNSETIFF, @

    return Socket{ .io = io };
}

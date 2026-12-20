const std = @import("std");
const mem = std.mem;
const Allocator = mem.Allocator;



pub const StringBuilder = struct {
    allocator: Allocator,
    string:[] u8,
    pub fn init(allocator:Allocator) StringBuilder {
        return .{
            .allocator = allocator,
            .string = "",
        };
    }


    pub fn append(self:*StringBuilder,str: []const u8) !void {
        const s = try mem.concat(self.allocator, u8, &.{self.string,str}); 
        self.allocator.free(self.string);
        self.string = s;
        return;
    }

    pub fn toOwnedString(self:*StringBuilder,allocator:Allocator) ![]u8 {
        const new_mem = try allocator.alloc(u8,self.string.len);
        @memcpy(new_mem, self.string);
        self.deinit();
        return new_mem;
    }


    pub fn deinit(self:*StringBuilder) void {
        if (self.string.len > 0) self.allocator.free(self.string);
    }

}; 

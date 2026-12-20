const std = @import("std");
const scanner = @import("lib/scanner.zig");
const token = @import("lib/token.zig");
const Token = @import("lib/token.zig").Token;
const Scanner = scanner.Scanner;
const expr = @import("lib/expr.zig");

pub fn main(init:std.process.Init) !void {
    // Prints to stderr, ignoring potential errors.
    const allocator = init.gpa;
    const arean_allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arean_allocator);
    defer arean_allocator.free(args);
    try processArgs(init.io,allocator, args);
}
pub fn run(allocator:std.mem.Allocator,code: []const u8) !void{
    var scn = try Scanner.init(allocator,code);
    defer scn.deinit(allocator);
    try scn.scanTokens();
    for (scn.tokens.items) |tok| {
        std.debug.print("{any}\n", .{tok});
        if (tok.literal) |literal|{
            const literalString = try token.literalToString(literal,allocator);
            defer allocator.free(literalString);
            std.debug.print("Literal Value {s}\n", .{literalString});
        }
    }
}

test "print expr trees"{
    const t = expr.Expr{.binary = .{
        .left = &.{ .literal = .{ .string = "x" } },
        .operator = .init(token.TokenType.PLUS, null, "",0),
        .right =&.{.grouping = .{.expression= &.{.binary =.{
                        .left = &.{.literal=.{.string="z"}},
                        .operator =.init(token.TokenType.MINUS,null,"",0),
                        .right= &.{.literal=.{.string="w"}},
                    }
            }
        },
    }
    }
    };

    const str = try expr.Expr.print(std.testing.allocator, &t);
    _ = &t;
    defer std.testing.allocator.free(str);
    try std.testing.expectEqualStrings(str, "+ x ( - z w )");
}


pub fn runFile(io:std.Io,allocator: std.mem.Allocator, fileName: [:0] const u8) !void{
    const content = try std.Io.Dir.cwd().readFileAlloc(io, fileName, allocator, .unlimited);
    defer allocator.free(content);
    errdefer allocator.free(content);
    try run(allocator,content);
}
pub fn interpreterMode(io:std.Io,allocator:std.mem.Allocator) !void {
    var stdin = std.Io.File.stdin();
    var stdout= std.Io.File.stdout();
    const buffer = try allocator.alloc(u8,1024);
    const writer_buffer = try allocator.alloc(u8,1024);
    defer allocator.free(writer_buffer);
    defer allocator.free(buffer);
    var reader = stdin.reader(io,buffer);
    var writer = stdout.writer(io,writer_buffer);
    while (true) {
        try writer.interface.writeAll(">> ");
        try writer.interface.flush();
        const contents = try reader.interface.takeDelimiter('\n');
        if (contents) |value|{
            if (std.mem.eql(u8, value, "exit")) break;
            if (std.mem.eql(u8, value, "clear")) {
                try writer.interface.writeAll("\x1B[H\x1B[2J\x1B[3J");
                try writer.interface.flush();
                continue;
            }
            try run(allocator,std.mem.trim(u8, value,"\r"));
        }
        else{
            break;
        }
    }
}

pub fn processArgs(io:std.Io,allocator:std.mem.Allocator,args: []const [:0]const u8) !void {
    if (args.len > 2) {
        std.debug.print("Usage : box [fileName]", .{});
        return;
    }
    if (args.len == 2) {
        try runFile(io,allocator,args[1]);
    } else {
        try interpreterMode(io,allocator);
    }
    return;
}





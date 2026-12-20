const token = @import("token.zig");
const std = @import("std");
const Allocator = std.mem.Allocator; 
const StringBuilder = @import("string_builder.zig").StringBuilder;
const tokenSymbol = token.tokenSymbol;
const allocPrint = std.fmt.allocPrint;


pub const Expr = union(enum)  {
    binary: Binary,
    unary: Unary,
    grouping: Grouping,
    literal: token.Literal,

    pub const Binary = struct {
        left: *const Expr,
        operator: token.Token,
        right: *const Expr
    };
    pub const Unary = struct {
        operator: token.Token,
        right: *const Expr
    };
    pub const Grouping = struct {
        expression: *const Expr,
    };

    pub fn print(gpa:Allocator,expr: *const Expr) ![]const u8{ 
        var expression: [] const u8 = undefined;

        switch (expr.*) {
            .binary=> |bin|{
                const left_expr_string = try print(gpa,bin.left);
                defer gpa.free(left_expr_string);
                const right_expr_string = try print(gpa,bin.right);
                defer gpa.free(right_expr_string);
                const op_symbol = tokenSymbol(bin.operator.tokenType);
                expression = try allocPrint(gpa, "{s} {s} {s}", .{op_symbol, left_expr_string,right_expr_string});
            },
            .grouping => |grp|{
                const expr_string = try print(gpa,grp.expression);
                defer gpa.free(expr_string);
                expression = try allocPrint(gpa, "( {s} )", .{expr_string});
            },
            .unary => |un|{
                const op_symbol = tokenSymbol(un.operator.tokenType);
                const expr_string = try print(gpa,un.right);
                defer gpa.free(expr_string);
                expression = try allocPrint(gpa, "{s} {s}", .{op_symbol,expr_string});
            },
            .literal => |lit|{
                const literal_string = try token.literalToString(lit, gpa);
                expression = literal_string;
            },
        }
        return expression;
    }
};





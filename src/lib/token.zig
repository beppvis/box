const std = @import("std");
pub const TokenType = enum {
    // one character
    LEFT_PAREN,
    RIGHT_PAREN,
    LEFT_BRACE,
    RIGHT_BRACE,
    COMMA,
    DOT,
    MINUS,
    PLUS,
    SEMICOLON,
    SLASH,
    STAR,
    // One or two character tokens.
    BANG,
    BANG_EQUAL,
    EQUAL,
    EQUAL_EQUAL,
    GREATER,
    GREATER_EQUAL,
    LESS,
    LESS_EQUAL,

    // Literals.
    IDENTIFIER,
    STRING,
    NUMBER,

    // Keywords.
    AND,
    CLASS,
    ELSE,
    FALSE,
    FUN,
    FOR,
    IF,
    NIL,
    OR,
    PRINT,
    RETURN,
    SUPER,
    THIS,
    TRUE,
    VAR,
    WHILE,

    EOF,
};
pub const NumericTag = enum{float,int};
pub const Numeric = union(NumericTag) {
    float:f32,
    int: i32,
};
pub const LiteralTag =  enum {numeric ,string};
pub const Literal = union(LiteralTag) { numeric: Numeric, string: []const u8 };

pub const Token = struct {
    tokenType: TokenType,
    literal: ?Literal,
    lexeme: []const u8,
    line: u8,
    const Self = @This();
    pub fn init(tokenType: TokenType, literal: ?Literal, lexeme: []const u8, line: u8) Self {
        return .{
            .tokenType = tokenType,
            .literal = literal,
            .lexeme = lexeme,
            .line = line
        };
    }
};
pub fn literalToString(literal:Literal ,allocator:std.mem.Allocator) ![]const u8{
    switch (literal) {
        .string => {return try std.fmt.allocPrint(allocator, "{s}",.{literal.string});},
        .numeric => {
            switch (literal.numeric) {
                .float => {return try std.fmt.allocPrint(allocator,"{d}",.{literal.numeric.float});},
                .int=> {return try std.fmt.allocPrint(allocator,"{d}",.{literal.numeric.int});},
            }
        },
    }
}

pub const keywords = std.StaticStringMap(TokenType).initComptime(.{
    .{"and",.AND},
    .{"class",.CLASS},
    .{"else",.ELSE},
    .{"false",.FALSE},
    .{"fun",.FUN},
    .{"for",.FOR},
    .{"if",.IF},
    .{"nil",.NIL},
    .{"or",.OR},
    .{"print",.PRINT},
    .{"return",.RETURN},
    .{"super",.SUPER},
    .{"this",.THIS},
    .{"true",.TRUE},
    .{"var",.VAR},
    .{"while",.WHILE},
});

// convert token type to their symbol
pub fn tokenSymbol(token_type:TokenType)[] const u8{
    return switch (token_type) {
        .PLUS => return "+",
        .MINUS => return "-",
        .BANG=> return "!",
        .BANG_EQUAL=> return "!=",
        .EQUAL => return "=",
        .EQUAL_EQUAL => return "==",
        .GREATER=> return ">",
        .GREATER_EQUAL => return ">=",
        .LESS=> return "<",
        .LESS_EQUAL => return "<=",
        .SEMICOLON=> return ";",
        else => @tagName(token_type),
    };
}

package parser2

import "core:fmt"

Token :: struct {
    file_index: int,
    value: union {
        TokenStringLit,
        TokenNumberLit,
        TokenBoolLit,
        TokenIdent,
        TokenSymbol,
    },
}

TokenStringLit :: distinct string

TokenNumberLit :: distinct u64

TokenBoolLit :: distinct bool

TokenIdent :: distinct string

TokenSymbol :: enum {
    Func,
    If,
    For,
    Let,
    Return,

    Plus,
    Minus,
    Star,
    FSlash,
    Eq,
    Caret,
    Colon,
    Semi,
    Period,
    Comma,
    OpenParen,
    CloseParen,
    OpenCurly,
    CloseCurly,

    U8,
    U16,
    U32,
    U64,
    I8,
    I16,
    I32,
    I64,
    F32,
    F64,
    Bool,
    String,
    Void,
}

symbol_as_string :: proc(symbol: TokenSymbol) -> string {
    switch symbol {
        case .Func: return "func"
        case .If: return "if"
        case .For: return "for"
        case .Let: return "lest"
        case .Return: return "return"
        case .Plus: return "+"
        case .Minus: return "-"
        case .Star: return "*"
        case .FSlash: return "/"
        case .Eq: return "="
        case .Caret: return "^"
        case .Colon: return ":"
        case .Semi: return ";"
        case .Period: return "."
        case .Comma: return ","
        case .OpenParen: return "("
        case .CloseParen: return ")"
        case .OpenCurly: return "{"
        case .CloseCurly: return "}"
        case .U8: return "u8"
        case .U16: return "u16"
        case .U32: return "u32"
        case .U64: return "u64"
        case .I8: return "i8"
        case .I16: return "i16"
        case .I32: return "i32"
        case .I64: return "i64"
        case .F32: return "f32"
        case .F64: return "f64"
        case .Bool: return "bool"
        case .String: return "string"
        case .Void: return "void"
    }

    fmt.panicf("token_as_string: invalid symbol %v", symbol)
}

token_len :: proc(token: Token) -> int {
    switch it in token.value {
        case TokenStringLit: return len(it) + 2
        case TokenNumberLit: return 2 // TODO: Calculate char count
        case TokenBoolLit:   return it ? 4 : 5
        case TokenIdent:     return len(it)
        case TokenSymbol:    return len(symbol_as_string(it))
    }

    fmt.panicf("token_len: invalid token %v", token)
}

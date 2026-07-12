package parser

import "core:fmt"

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

parse_ascii_digit :: proc(c: u8) -> u64 {
    return u64(c - 48)
}

is_numeric :: proc(c: u8) -> bool {
    return c >= '0' &&  c <= '9'
}

is_alpha :: proc(c: u8) -> bool {
    return (c >= 65 && c <=90) || (c >= 97 && c <= 122)
}

is_space :: proc(c: u8) -> bool {
    return c == ' ' || c == '\n' || c == '\t'
}

lex :: proc(content: string) -> [dynamic]Token {
    tokens: [dynamic]Token
    i := 0

    for i < len(content) {
        if (is_space(content[i])) {
            i += 1
            continue
        }

        token_start := i

        if is_numeric(content[i]) {
            num := parse_ascii_digit(content[i])
            i += 1

            for i < len(content) && (is_numeric(content[i]) || content[i] == '_') {
                if content[i] == '_' do continue

                num *= 10
                num += parse_ascii_digit(content[i])
                i += 1
            }

            append(&tokens, Token { token_start, cast(TokenNumberLit)num })
            continue
        }

        if content[i] == '"' {
            i += 1

            for i < len(content) && content[i] != '"' {
                i += 1
            }

            if i >= len(content) {
                fmt.panicf("Expected end of string, but got end of file")
            }

            i += 1

            append(&tokens, Token { token_start, cast(TokenStringLit)content[token_start + 1:i - 1] })
            continue
        }

        switch content[i] {
            case '+':
                append(&tokens, Token { token_start, .Plus })
                i += 1
                continue
            case '-':
                append(&tokens, Token { token_start, .Minus })
                i += 1
                continue
            case '*':
                append(&tokens, Token { token_start, .Star })
                i += 1
                continue
            case '/':
                append(&tokens, Token { token_start, .FSlash })
                i += 1
                continue
            case '=':
                append(&tokens, Token { token_start, .Eq })
                i += 1
                continue
            case '^':
                append(&tokens, Token { token_start, .Caret })
                i += 1
                continue
            case ':':
                append(&tokens, Token { token_start, .Colon })
                i += 1
                continue
            case ';':
                append(&tokens, Token { token_start, .Semi })
                i += 1
                continue
            case '.':
                append(&tokens, Token { token_start, .Period })
                i += 1
                continue
            case ',':
                append(&tokens, Token { token_start, .Comma })
                i += 1
                continue
            case '(':
                append(&tokens, Token { token_start, .OpenParen })
                i += 1
                continue
            case ')':
                append(&tokens, Token { token_start, .CloseParen })
                i += 1
                continue
            case '{':
                append(&tokens, Token { token_start, .OpenCurly })
                i += 1
                continue
            case '}':
                append(&tokens, Token { token_start, .CloseCurly })
                i += 1
                continue
        }

        if is_alpha(content[i]) || content[i] == '_' || content[i] == '@' {
            i += 1
            for i < len(content) && (is_alpha(content[i]) || is_numeric(content[i]) || content[i] == '_') {
                i += 1
            }

            slice := content[token_start:i]

            switch slice {
                case "func":
                    append(&tokens, Token { token_start, .Func })
                case "true":
                    append(&tokens, Token { token_start, true })
                case "false":
                    append(&tokens, Token { token_start, false })
                case "if":
                    append(&tokens, Token { token_start, .If })
                case "for":
                    append(&tokens, Token { token_start, .For })
                case "let":
                    append(&tokens, Token { token_start, .Let })
                case "return":
                    append(&tokens, Token { token_start, .Return })
                case "u8":
                    append(&tokens, Token { token_start, .U8 })
                case "u16":
                    append(&tokens, Token { token_start, .U16 })
                case "u32":
                    append(&tokens, Token { token_start, .U32 })
                case "u64":
                    append(&tokens, Token { token_start, .U64 })
                case "i8":
                    append(&tokens, Token { token_start, .I8 })
                case "i16":
                    append(&tokens, Token { token_start, .I16 })
                case "i32":
                    append(&tokens, Token { token_start, .I32 })
                case "i64":
                    append(&tokens, Token { token_start, .I64 })
                case "f32":
                    append(&tokens, Token { token_start, .F32 })
                case "f64":
                    append(&tokens, Token { token_start, .F64 })
                case "bool":
                    append(&tokens, Token { token_start, .Bool })
                case "string":
                    append(&tokens, Token { token_start, .String })
                case "void":
                    append(&tokens, Token { token_start, .Void })
                case:
                    append(&tokens, Token { token_start, cast(TokenIdent)slice })
            }

            continue
        }

        fmt.panicf("lex: unexpected character %v", cast(rune)content[i])
    }

    return tokens
}

package parser

import "core:fmt"

ParseContext :: struct {
    cursor: int,
    file_name: string,
    tokens: [dynamic]Token,
    diagnostics: [dynamic]Diagnostic,
}

parse_program :: proc(ctx: ^ParseContext) -> (program: ^Program, ok: bool) {
    funcs: [dynamic]^Func

    for ctx.cursor < len(ctx.tokens) {
        func, ok := parse_func(ctx)
        if !ok do return {}, false
        append(&funcs, func)
    }

    return make_program(funcs), true
}

parse_func :: proc(ctx: ^ParseContext) -> (func: ^Func, ok: bool) {
    expect_symbol(ctx, .Func) or_return
    name := expect_ident(ctx) or_return
    expect_symbol(ctx, .OpenParen) or_return
    expect_symbol(ctx, .CloseParen) or_return
    body := parse_stmt(ctx) or_return

    return make_func(cast(string)name, body), true
}

parse_stmt :: proc(ctx: ^ParseContext) -> (stmt: ^Stmt, ok: bool) {
    statements: [dynamic]^Stmt

    if peek_symbol(ctx, .OpenCurly) {
        consume_token(ctx)
        for has_token(ctx) && !peek_symbol(ctx, .CloseCurly) {
            child_stmt := parse_stmt(ctx) or_return
            append(&statements, child_stmt)
        }
        expect_symbol(ctx, .CloseCurly)

        return make_block(statements), true
    }

    if peek_symbol(ctx, .If) {
        consume_token(ctx)
        condition := parse_expr(ctx) or_return
        body := parse_stmt(ctx) or_return
        return make_if(condition, body), true
    }

    if peek_symbol(ctx, .For) {
        consume_token(ctx)
        condition := parse_expr(ctx) or_return
        body := parse_stmt(ctx) or_return
        return make_for(condition, body), true
    }

    if peek_symbol(ctx, .Print) {
        consume_token(ctx)
        value := parse_expr(ctx) or_return
        return make_print(value), true
    }

    if peek_symbol(ctx, .Return) {
        consume_token(ctx)
        return make_return(), true
    }

    parse_error_here(ctx, "Expected '{', 'if' or 'return'")
    return {}, false
}

parse_expr :: proc(ctx: ^ParseContext) -> (expr: ^Expr, ok: bool) {
    left := parse_expr_leaf(ctx) or_return

    if symbol, ok := peek_symbol(ctx); !ok {
        if op, ok := symbol_to_binop_op(symbol); ok {
            consume_token(ctx)
            right := parse_expr(ctx) or_return
            return make_binary_op(left, op, right), true
        }
    }

    return left, true
}

parse_expr_leaf :: proc(ctx: ^ParseContext) -> (expr: ^Expr, ok: bool) {
    token := expect_token(ctx) or_return
    switch it in token.value {
        case TokenStringLit:
            panic("parse_expr_leaf: string literals not implemented")
        case TokenNumberLit:
            return make_number_lit(auto_cast it), true
        case TokenBoolLit:
            return make_bool_lit(auto_cast it), true
        case TokenIdent:
            panic("parse_expr_leaf: identifiers not implemented")
        case TokenSymbol:
            panic("parse_expr_leaf: symbols not implemented")
    }

    panic("parse_expr_leaf: not implemented")
}

symbol_to_binop_op :: proc(symbol: TokenSymbol) -> (kind: BinaryOpKind, ok: bool) {
    #partial switch symbol {
        case .Plus: return .Add, true
        case .Minus: return .Sub, true
        case .Star: return .Mul, true
        case .FSlash: return .Div, true
    }

    return nil, false
}

has_token :: proc(ctx: ^ParseContext) -> bool {
    return ctx.cursor < len(ctx.tokens)
}

peek_token :: proc(ctx: ^ParseContext) -> (token: Token, ok: bool) {
    if ctx.cursor >= len(ctx.tokens) {
        return {}, false
    }

    token = ctx.tokens[ctx.cursor]
    ok = true
    return
}

expect_token :: proc(ctx: ^ParseContext) -> (token: Token, ok: bool) {
    if ctx.cursor >= len(ctx.tokens) {
        return {}, false
    }

    token = ctx.tokens[ctx.cursor]
    ok = true
    if ok {
        consume_token(ctx)
    } else {
        parse_error_here(ctx, "Unexpected end of file")
    }

    return
}

consume_token :: proc(ctx: ^ParseContext) {
    ctx.cursor += 1
}

expect_string_lit :: proc(ctx: ^ParseContext) -> (ident: TokenStringLit, ok: bool) {
    token, token_ok := peek_token(ctx)
    if !token_ok {
        parse_error_here(ctx, "Expected string literal")
        return "", false
    }

    ident, ok = token.value.(TokenStringLit)
    if ok {
        consume_token(ctx)
    } else {
        parse_error_here(ctx, "Expected string literal")
    }

    return
}

expect_number_lit :: proc(ctx: ^ParseContext) -> (ident: TokenNumberLit, ok: bool) {
    token, token_ok := peek_token(ctx)
    if !token_ok {
        return 0, false
    }

    ident, ok = token.value.(TokenNumberLit)
    if ok {
        consume_token(ctx)
    } else {
        parse_error_here(ctx, "Expected number literal")
    }

    return
}

expect_bool_lit :: proc(ctx: ^ParseContext) -> (ident: TokenBoolLit, ok: bool) {
    token, token_ok := peek_token(ctx)
    if !token_ok {
        return false, false
    }

    ident, ok = token.value.(TokenBoolLit)
    if ok {
        consume_token(ctx)
    } else {
        parse_error_here(ctx, "Expected bool literal")
    }

    return
}

expect_ident :: proc(ctx: ^ParseContext) -> (ident: TokenIdent, ok: bool) {
    token, token_ok := peek_token(ctx)
    if !token_ok {
        return "", false
    }

    ident, ok = token.value.(TokenIdent)
    if ok {
        consume_token(ctx)
    } else {
        parse_error_here(ctx, "Expected identifier")
    }

    return
}

peek_symbol_any :: proc(ctx: ^ParseContext) -> (symbol: TokenSymbol, ok: bool) {
    token, token_ok := peek_token(ctx)
    if !token_ok {
        return {}, false
    }

    symbol, ok = token.value.(TokenSymbol)
    return
}

peek_symbol_exact :: proc(ctx: ^ParseContext, expected_symbol: TokenSymbol) -> bool {
    any_symbol, symbol_ok := peek_symbol_any(ctx)
    if !symbol_ok {
        return false
    }

    return any_symbol == expected_symbol
}

peek_symbol :: proc {
    peek_symbol_any,
    peek_symbol_exact,
}

expect_symbol :: proc(ctx: ^ParseContext, expected_symbol: TokenSymbol) -> bool {
    any_symbol, symbol_ok := peek_symbol(ctx)
    if !symbol_ok {
        parse_error_here(ctx, "Expected symbol")
        return false
    }

    if any_symbol != expected_symbol {
        parse_error_here(ctx, symbol_expected_error_message(expected_symbol))
        return false
    }

    consume_token(ctx)
    return true
}

symbol_as_string :: proc(symbol: TokenSymbol) -> string {
    switch symbol {
        case .Func: return "func"
        case .If: return "if"
        case .For: return "for"
        case .Print: return "print"
        case .Return: return "return"
        case .Plus: return "+"
        case .Minus: return "-"
        case .Star: return "*"
        case .FSlash: return "/"
        case .OpenParen: return "("
        case .CloseParen: return ")"
        case .OpenCurly: return "{"
        case .CloseCurly: return "}"
    }

    fmt.panicf("token_as_string: invalid symbol %v", symbol)
}

symbol_expected_error_message :: proc(symbol: TokenSymbol) -> string {
    switch symbol {
        case .Func: return "Expected 'func'"
        case .If: return "Expected 'if'"
        case .For: return "Expected 'for'"
        case .Print: return "Expected 'print'"
        case .Return: return "Expected 'return'"
        case .Plus: return "Expected '+'"
        case .Minus: return "Expected '-'"
        case .Star: return "Expected '*'"
        case .FSlash: return "Expected '/'"
        case .OpenParen: return "Expected '('"
        case .CloseParen: return "Expected ')'"
        case .OpenCurly: return "Expected '{'"
        case .CloseCurly: return "Expected '}'"
    }

    fmt.panicf("symbol_expected_error_message: invalid symbol %v", symbol)
}

token_len :: proc(token: Token) -> int {
    switch it in token.value {
        case TokenStringLit:
            return len(it) + 2
        case TokenNumberLit:
            return 2 // TODO: Calculate char count
        case TokenBoolLit:
            return it ? 4 : 5
        case TokenIdent:
            return len(it)
        case TokenSymbol:
            return len(symbol_as_string(it))
    }

    fmt.panicf("token_len: invalid token %v", token)
}

make_parse_context :: proc(file_name: string, tokens: [dynamic]Token) -> ParseContext {
    return {
        file_name = file_name,
        tokens = tokens,
    }
}

parse_error_here :: proc(ctx: ^ParseContext, message: string) {
    file_info: Maybe(DiangosticFileInfo)

    token, ok := peek_token(ctx)
    if ok {
        file_start_index := token.file_index
        file_end_index := token.file_index + token_len(token)
        file_info = DiangosticFileInfo {
            name = ctx.file_name,
            start_index = file_start_index,
            end_index = file_end_index,
        }
    }

    append(&ctx.diagnostics, make_diagnostic(.Error, message, file_info))
}

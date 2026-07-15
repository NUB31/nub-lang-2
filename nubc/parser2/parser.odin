package parser2

ParseContext :: struct {
    cursor: int,
    file_name: string,
    tokens: [dynamic]Token,
    diagnostics: [dynamic]Diagnostic,
}

make_parse_context :: proc(file_name: string, tokens: [dynamic]Token) -> ParseContext {
    return {
        file_name = file_name,
        tokens = tokens,
        cursor = 0,
    }
}

@(require_results)
parse_program :: proc(ctx: ^ParseContext) -> (program: ^Program, ok: bool) {
    funcs: [dynamic]^Func

    for can_continue(ctx) {
        if consume_symbol(ctx, .Func) {
            name := expect_ident(ctx) or_return
            expect_symbol(ctx, .OpenParen) or_return
            expect_symbol(ctx, .CloseParen) or_return
            expect_symbol(ctx, .Colon) or_return
            type := parse_type(ctx) or_return
            body := parse_stmt(ctx) or_return

            append(&funcs, make_func(auto_cast name, type, body))
            continue
        }

        parse_error_here(ctx, "Expected 'func'")
        return {}, false
    }

    return make_program(funcs), true
}

@(require_results)
parse_stmt :: proc(ctx: ^ParseContext) -> (stmt: ^Stmt, ok: bool) {
    if consume_symbol(ctx, .OpenCurly) {
        body: [dynamic]^Stmt

        for !consume_symbol(ctx, .CloseCurly) {
            if !can_continue(ctx) {
                parse_error_here(ctx, "Missing closing '}' in block")
                return nil, false
            }

            child := parse_stmt(ctx) or_return
            append(&body, child)
        }

        return make_stmt_block(body), true
    }

    if consume_symbol(ctx, .Let) {
        name := expect_ident(ctx) or_return
        expect_symbol(ctx, .Colon) or_return
        type := parse_type(ctx) or_return
        expect_symbol(ctx, .Eq) or_return
        value := parse_expr(ctx) or_return
        return make_stmt_var_decl(auto_cast name, type, value), true
    }

    if consume_symbol(ctx, .If) {
        condition := parse_expr(ctx) or_return
        body := parse_stmt(ctx) or_return
        return make_stmt_if(condition, body), true
    }

    if consume_symbol(ctx, .For) {
        condition := parse_expr(ctx) or_return
        body := parse_stmt(ctx) or_return
        return make_stmt_for(condition, body), true
    }

    if consume_symbol(ctx, .Return) {
        return make_stmt_return(), true
    }

    if ident, ok := peek_ident(ctx); ok {
        if ident == "@print" {
            advance(ctx)
            expect_symbol(ctx, .OpenParen) or_return
            value := parse_expr(ctx) or_return
            expect_symbol(ctx, .CloseParen) or_return
            return make_stmt_print(value), true
        }
    }

    if expr, ok := try(ctx, parse_expr); ok {
        if consume_symbol(ctx, .OpenParen) {
            parameters: [dynamic]^Expr

            if !consume_symbol(ctx, .CloseParen) {
                if !can_continue(ctx) {
                    parse_error_here(ctx, "Missing closing ')' in function call")
                    return nil, false
                }

                first := parse_expr(ctx) or_return
                append(&parameters, first)

                for consume_symbol(ctx, .Comma) {
                    param := parse_expr(ctx) or_return
                    append(&parameters, param)
                }
            }

            return make_stmt_call(expr, parameters), true
        } else {
            parse_error_here(ctx, "Expected '('")
            return nil, false
        }
    }

    parse_error_here(ctx, "Expected '{', 'let', 'if', 'for', 'return', '@print' or function call")
    return nil, false
}

@(require_results)
parse_expr :: proc(ctx: ^ParseContext) -> (expr: ^Expr, ok: bool) {
    left := parse_expr_leaf(ctx) or_return

    for true {
        if symbol, ok := peek_symbol(ctx); ok {
            if op, ok := symbol_to_binop_op(symbol); ok {
                advance(ctx)
                right := parse_expr(ctx) or_return
                left = make_expr_binary_op(left, op, right)
                continue
            }
        }

        break
    }

    return left, true
}

@(require_results)
parse_expr_leaf :: proc(ctx: ^ParseContext) -> (expr: ^Expr, ok: bool) {
    if string_lit, ok := consume_string_lit(ctx); ok {
        panic("parse_expr_leaf: string literals not implemented")
    }

    if number_lit, ok := consume_number_lit(ctx); ok {
        return make_expr_number_lit(auto_cast number_lit), true
    }

    if bool_lit, ok := consume_bool_lit(ctx); ok {
        return make_expr_bool_lit(auto_cast bool_lit), true
    }

    if ident, ok := consume_ident(ctx); ok {
        return make_expr_ident(auto_cast ident), true
    }

    if symbol, ok := consume_symbol(ctx); ok {
        panic("parse_expr_leaf: symbols not implemented")
    }

    parse_error_here(ctx, "Expected an expression")
    return nil, false
}

symbol_to_binop_op :: proc(symbol: TokenSymbol) -> (kind: ExprBinaryOpKind, ok: bool) {
    #partial switch symbol {
        case .Plus: return .Add, true
        case .Minus: return .Sub, true
        case .Star: return .Mul, true
        case .FSlash: return .Div, true
    }

    return nil, false
}

@(require_results)
parse_type :: proc(ctx: ^ParseContext) -> (expr: ^Type, ok: bool) {
    if consume_symbol(ctx, .Caret) {
        to := parse_type(ctx) or_return
        return make_type_pointer(to), true
    }

    if consume_symbol(ctx, .U8)     do return make_type_primitive(.U8),     true
    if consume_symbol(ctx, .U16)    do return make_type_primitive(.U16),    true
    if consume_symbol(ctx, .U32)    do return make_type_primitive(.U32),    true
    if consume_symbol(ctx, .U64)    do return make_type_primitive(.U64),    true
    if consume_symbol(ctx, .I8)     do return make_type_primitive(.I8),     true
    if consume_symbol(ctx, .I16)    do return make_type_primitive(.I16),    true
    if consume_symbol(ctx, .I32)    do return make_type_primitive(.I32),    true
    if consume_symbol(ctx, .I64)    do return make_type_primitive(.I64),    true
    if consume_symbol(ctx, .F32)    do return make_type_primitive(.F32),    true
    if consume_symbol(ctx, .F64)    do return make_type_primitive(.F64),    true
    if consume_symbol(ctx, .Bool)   do return make_type_primitive(.Bool),   true
    if consume_symbol(ctx, .String) do return make_type_primitive(.String), true
    if consume_symbol(ctx, .Void)   do return make_type_primitive(.Void),   true

    if ident, ok := consume_ident(ctx); ok {
        return make_type_named(auto_cast ident), true
    }

    parse_error_here(ctx, "Expected a type")
    return nil, false
}

@(require_results)
can_continue :: proc(ctx: ^ParseContext) -> bool {
    return ctx.cursor < len(ctx.tokens)
}

advance :: proc(ctx: ^ParseContext) {
    ctx.cursor += 1
}

@(require_results)
peek_symbol_any :: proc(ctx: ^ParseContext) -> (symbol: TokenSymbol, ok: bool) {
    can_continue(ctx) or_return
    symbol, ok = ctx.tokens[ctx.cursor].value.(TokenSymbol)
    return
}

@(require_results)
peek_symbol_exact :: proc(ctx: ^ParseContext, expected_symbol: TokenSymbol) -> bool {
    can_continue(ctx) or_return
    symbol, ok := ctx.tokens[ctx.cursor].value.(TokenSymbol)
    return ok && symbol == expected_symbol
}

peek_symbol :: proc {
    peek_symbol_any,
    peek_symbol_exact,
}

@(require_results)
consume_symbol_any :: proc(ctx: ^ParseContext) -> (symbol: TokenSymbol, ok: bool) {
    symbol, ok = peek_symbol(ctx)
    if ok do advance(ctx)
    return
}

@(require_results)
consume_symbol_exact :: proc(ctx: ^ParseContext, expected_symbol: TokenSymbol) -> bool {
    ok := peek_symbol(ctx, expected_symbol)
    if ok do advance(ctx)
    return ok
}

consume_symbol :: proc {
    consume_symbol_any,
    consume_symbol_exact,
}

@(require_results)
expect_symbol_any :: proc(ctx: ^ParseContext) -> (symbol: TokenSymbol, ok: bool) {
    symbol, ok = consume_symbol(ctx)
    if !ok do parse_error_here(ctx, "Expected a symbol")
    return
}

@(require_results)
expect_symbol_exact :: proc(ctx: ^ParseContext, expected_symbol: TokenSymbol) -> bool {
    ok := consume_symbol(ctx, expected_symbol)
    if !ok do parse_error_here(ctx, expected_symbol_msg(expected_symbol))
    return ok
}

expect_symbol :: proc {
    expect_symbol_any,
    expect_symbol_exact,
}

@(require_results)
peek_ident :: proc(ctx: ^ParseContext) -> (ident: TokenIdent, ok: bool) {
    can_continue(ctx) or_return
    ident, ok = ctx.tokens[ctx.cursor].value.(TokenIdent)
    return
}

@(require_results)
consume_ident :: proc(ctx: ^ParseContext) -> (ident: TokenIdent, ok: bool) {
    ident, ok = peek_ident(ctx)
    if ok do advance(ctx)
    return
}

@(require_results)
expect_ident :: proc(ctx: ^ParseContext) -> (ident: TokenIdent, ok: bool) {
    ident, ok = consume_ident(ctx)
    if !ok do parse_error_here(ctx, "Expected identifier")
    return
}

@(require_results)
peek_string_lit :: proc(ctx: ^ParseContext) -> (string_lit: TokenStringLit, ok: bool) {
    can_continue(ctx) or_return
    string_lit, ok = ctx.tokens[ctx.cursor].value.(TokenStringLit)
    return
}

@(require_results)
consume_string_lit :: proc(ctx: ^ParseContext) -> (string_lit: TokenStringLit, ok: bool) {
    string_lit, ok = peek_string_lit(ctx)
    if ok do advance(ctx)
    return
}

@(require_results)
expect_string_lit :: proc(ctx: ^ParseContext) -> (string_lit: TokenStringLit, ok: bool) {
    string_lit, ok = consume_string_lit(ctx)
    if !ok do parse_error_here(ctx, "Expected string literal")
    return
}

@(require_results)
peek_number_lit :: proc(ctx: ^ParseContext) -> (number_lit: TokenNumberLit, ok: bool) {
    can_continue(ctx) or_return
    number_lit, ok = ctx.tokens[ctx.cursor].value.(TokenNumberLit)
    return
}

@(require_results)
consume_number_lit :: proc(ctx: ^ParseContext) -> (number_lit: TokenNumberLit, ok: bool) {
    number_lit, ok = peek_number_lit(ctx)
    if ok do advance(ctx)
    return
}

@(require_results)
expect_number_lit :: proc(ctx: ^ParseContext) -> (number_lit: TokenNumberLit, ok: bool) {
    number_lit, ok = consume_number_lit(ctx)
    if !ok do parse_error_here(ctx, "Expected number literal")
    return
}

@(require_results)
peek_bool_lit :: proc(ctx: ^ParseContext) -> (bool_lit: TokenBoolLit, ok: bool) {
    can_continue(ctx) or_return
    bool_lit, ok = ctx.tokens[ctx.cursor].value.(TokenBoolLit)
    return
}

@(require_results)
consume_bool_lit :: proc(ctx: ^ParseContext) -> (bool_lit: TokenBoolLit, ok: bool) {
    bool_lit, ok = peek_bool_lit(ctx)
    if ok do advance(ctx)
    return
}

@(require_results)
expect_bool_lit :: proc(ctx: ^ParseContext) -> (bool_lit: TokenBoolLit, ok: bool) {
    bool_lit, ok = consume_bool_lit(ctx)
    if !ok do parse_error_here(ctx, "Expected string literal")
    return
}

expected_symbol_msg :: proc(symbol: TokenSymbol) -> string {
    switch symbol {
        case .Func: return "Expected 'func'"
        case .If: return "Expected 'if'"
        case .For: return "Expected 'for'"
        case .Let: return "Expected 'let'"
        case .Return: return "Expected 'return'"
        case .Plus: return "Expected '+'"
        case .Minus: return "Expected '-'"
        case .Star: return "Expected '*'"
        case .FSlash: return "Expected '/'"
        case .Eq: return "Expected '='"
        case .Caret: return "Expected '^'"
        case .Colon: return "Expected ':'"
        case .Semi: return "Expected ';'"
        case .Period: return "Expected '.'"
        case .Comma: return "Expected ','"
        case .OpenParen: return "Expected '('"
        case .CloseParen: return "Expected ')'"
        case .OpenCurly: return "Expected '{'"
        case .CloseCurly: return "Expected '}'"
        case .U8: return "Expected 'u8'"
        case .U16: return "Expected 'u16'"
        case .U32: return "Expected 'u32'"
        case .U64: return "Expected 'u64'"
        case .I8: return "Expected 'i8'"
        case .I16: return "Expected 'i16'"
        case .I32: return "Expected 'i32'"
        case .I64: return "Expected 'i64'"
        case .F32: return "Expected 'f32'"
        case .F64: return "Expected 'f64'"
        case .Bool: return "Expected 'bool'"
        case .String: return "Expected 'string'"
        case .Void: return "Expected 'void'"
    }

    panic("symbol_expected_error_message: invalid symbol")
}

parse_error_here :: proc(ctx: ^ParseContext, message: string) {
    if len(ctx.tokens) == 0 {
        append(&ctx.diagnostics, make_diagnostic(.Error, message, nil))
        return
    }

    token := ctx.tokens[min(ctx.cursor, len(ctx.tokens) - 1)]
    file_info := DiangosticFileInfo {
        name = ctx.file_name,
        start_index = token.file_index,
        end_index = token.file_index + token_len(token),
    }

    append(&ctx.diagnostics, make_diagnostic(.Error, message, file_info))
}

Checkpoint :: struct {
    cursor:      int,
    diag_len:    int,
}

save :: proc(ctx: ^ParseContext) -> Checkpoint {
    return { cursor = ctx.cursor, diag_len = len(ctx.diagnostics) }
}

restore :: proc(ctx: ^ParseContext, cp: Checkpoint) {
    ctx.cursor = cp.cursor
    resize(&ctx.diagnostics, cp.diag_len)
}

try :: proc(ctx: ^ParseContext, p: proc(ctx: ^ParseContext) -> ($T, bool)) -> (result: T, ok: bool) {
    cp := save(ctx)
    result, ok = p(ctx)
    if !ok {
        restore(ctx, cp)
    }
    return
}

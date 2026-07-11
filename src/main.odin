package main

import "core:os"
import "core:fmt"
import "ir"
import "parser"

main :: proc() {
    if len(os.args) == 1 {
        fmt.eprintln("ERROR: no input files")
    }

    for arg in os.args[1:] {
        file_content, err := os.read_entire_file(arg, context.allocator)
        if err != nil {
            os.print_error(os.stdout, err, "ERROR")
            return
        }

        compile_file(arg, transmute(string) file_content)
    }
}

compile_file :: proc(file_name: string, file_content: string) {
    tokens := parser.lex(file_content)

    parse_context := parser.make_parse_context(file_name, tokens)
    program, ok := parser.parse_program(&parse_context)
    for diagnostic in parse_context.diagnostics {
        print_diagnostic(diagnostic, file_content)
    }

    if !ok do return

    parser.dump_program(program)

    ctx: ir.Context
    gen_program(&ctx, program)
    ir.dump_program(&ctx.program)
    ir.eval_program(&ctx.program)
}

gen_program :: proc(ctx: ^ir.Context, program: ^parser.Program) {
    for func in program.funcs {
        gen_func(ctx, func)
    }
}

gen_func :: proc(ctx: ^ir.Context, func: ^parser.Func) {
    ir.begin_func(ctx, func.name)
    gen_stmt(ctx, func.body)

    // implicit return
    if !ir.is_current_block_terminated(ctx) {
        ir.ret(ctx)
    }
}

gen_stmt :: proc(ctx: ^ir.Context, stmt: ^parser.Stmt) {
    switch &it in stmt {
        case parser.Block:
            gen_block(ctx, &it)
        case parser.If:
            gen_if(ctx, &it)
        case parser.Print:
            gen_print(ctx, &it)
        case parser.Return:
            ir.ret(ctx)
    }
}

gen_block :: proc(ctx: ^ir.Context, stmt: ^parser.Block) {
    for it in stmt.statements {
        gen_stmt(ctx, it)
    }
}

gen_if :: proc(ctx: ^ir.Context, stmt: ^parser.If) {
    condition := gen_expr(ctx, stmt.condition)

    if_true := ir.add_block(ctx)
    if_false := ir.add_block(ctx)

    ir.jeq(ctx, condition, if_true, if_false)

    ir.set_active_block(ctx, if_true)
    gen_stmt(ctx, stmt.then)
    if !ir.is_current_block_terminated(ctx) {
        ir.jmp(ctx, if_false)
    }

    ir.set_active_block(ctx, if_false)
}

gen_print :: proc(ctx: ^ir.Context, stmt: ^parser.Print) {
    ir.print(ctx, gen_expr(ctx, stmt.value))
}

gen_expr :: proc(ctx: ^ir.Context, expr: ^parser.Expr) -> ir.Operand {
    switch &it in expr {
        case parser.BoolLit:
            return ir.const_bool(it.value)
        case parser.NumberLit:
            return ir.const_u64(it.value)
        case parser.BinaryOp:
            return gen_binary_op(ctx, &it)
        case parser.UnaryOp:
            return gen_unary_op(ctx, &it)
    }

    panic("gen_expr: invalid expression")
}

gen_binary_op :: proc(ctx: ^ir.Context, expr: ^parser.BinaryOp) -> ir.Operand {
    left := gen_expr(ctx, expr.left)
    right := gen_expr(ctx, expr.right)

    switch expr.op {
        case .Add:   return ir.add(ctx, left, right)
        case .Sub:   return ir.sub(ctx, left, right)
        case .Mul:   return ir.mul(ctx, left, right)
        case .Div:   return ir.div(ctx, left, right)
        case .Mod:   return ir.mod(ctx, left, right)
        case .And:   return ir.and(ctx, left, right)
        case .Or:    return ir.or(ctx, left, right)
        case .Xor:   return ir.xor(ctx, left, right)
        case .Shl:   return ir.shl(ctx, left, right)
        case .Shr:   return ir.shr(ctx, left, right)
        case .CmpEq: return ir.cmp_eq(ctx, left, right)
        case .CmpNe: return ir.cmp_ne(ctx, left, right)
        case .CmpLt: return ir.cmp_lt(ctx, left, right)
        case .CmpLe: return ir.cmp_le(ctx, left, right)
        case .CmpGt: return ir.cmp_gt(ctx, left, right)
        case .CmpGe: return ir.cmp_ge(ctx, left, right)
    }

    fmt.panicf("gen_binary_op: invalid binary op %v", expr.op)
}

gen_unary_op :: proc(ctx: ^ir.Context, expr: ^parser.UnaryOp) -> ir.Operand {
    operand := gen_expr(ctx, expr.operand)

    switch expr.op {
        case .Neg: return ir.neg(ctx, operand)
        case .Not: return ir.not(ctx, operand)
    }

    fmt.panicf("gen_unary_op: invalid unary op %v", expr.op)
}

COLOR_ERROR     :: "\e[0;31m"
COLOR_WARNING   :: "\e[0;33m"
COLOR_INFO      :: "\e[0;34m"
COLOR_WHIE_BOLD :: "\e[1;37m"
COLOR_WHITE_DIM :: "\e[0;37m"
COLOR_RESET     :: "\e[0m"

print_diagnostic :: proc(diagnostic: parser.Diagnostic, file_content: string) {
    if file_info, ok := diagnostic.file_info.(parser.DiangosticFileInfo); ok {
        line, col, line_start_index, line_end_index := get_diagnostic_file_preview_values(file_content, file_info.start_index, file_info.end_index)

        fmt.eprintf("%v%v:%v:%v%v ", COLOR_WHIE_BOLD, file_info.name, line, col, COLOR_RESET)

        print_diagnostic_severity_and_message(diagnostic.severity, diagnostic.message)
        fmt.eprintln()

        fmt.eprintf(" %v%3v%v %v", COLOR_WHITE_DIM, line, COLOR_RESET, "┃")
        fmt.eprintf(file_content[line_start_index:line_end_index])
        fmt.eprintln()

        underline_start := file_info.start_index - line_start_index
        underline_len := file_info.end_index - file_info.start_index

        fmt.eprintf("     ┃")

        for i := 0; i < underline_start; i += 1 {
            fmt.eprintf(" ")
        }

        for i := 0; i < underline_len; i += 1 {
            switch diagnostic.severity {
                case .Info:
                    fmt.eprintf("%v^%v", COLOR_INFO, COLOR_RESET)
                case .Warning:
                    fmt.eprintf("%v^%v", COLOR_WARNING, COLOR_RESET)
                case .Error:
                    fmt.eprintf("%v^%v", COLOR_ERROR, COLOR_RESET)
            }
        }

        fmt.eprintln()
    } else {
        print_diagnostic_severity_and_message(diagnostic.severity, diagnostic.message)
        fmt.eprintln()
    }
}

print_diagnostic_severity_and_message :: proc(severity: parser.DiagnosticSeverity, message: string) {
    switch severity {
        case .Info:
            fmt.eprintf("%vinfo:%v %v", COLOR_INFO, COLOR_RESET, message)
        case .Warning:
            fmt.eprintf("%vwarning:%v %v", COLOR_WARNING, COLOR_RESET, message)
        case .Error:
            fmt.eprintf("%verror:%v %v", COLOR_ERROR, COLOR_RESET, message)
    }
}

get_diagnostic_file_preview_values :: proc(file_content: string, token_start_index: int, token_end_index: int) -> (line := 1, col := 0, line_start_index: int, line_end_index: int) {
    for i := token_start_index; i >= 0; i -= 1 {
        if file_content[i] == '\n' {
            line_start_index = i + 1
            break
        }
    }

    for i := token_end_index; i < len(file_content); i += 1 {
        if file_content[i] == '\n' {
            line_end_index = i
            break
        }
    }

    found_col := false

    for i := token_start_index; i >= 0; i -= 1 {
        if file_content[i] == '\n' {
            line += 1
            found_col = true
        }

        if !found_col {
            col += 1
        }
    }

    return
}

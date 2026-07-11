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
        parser.print_diagnostic(diagnostic, file_content)
    }

    if !ok do return

    parser.dump_program(program)

    ctx: ir.Context
    gen_program(&ctx, program)
    ir.dump_program(&ctx.program)
    // ir.eval_program(&ctx.program)
    ir.emit_qbe(&ctx.program)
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
        case parser.For:
            gen_for(ctx, &it)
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

    if_body := ir.add_block(ctx)
    if_end := ir.add_block(ctx)

    ir.jeq(ctx, condition, if_body, if_end)

    ir.set_active_block(ctx, if_body)
    gen_stmt(ctx, stmt.body)
    if !ir.is_current_block_terminated(ctx) {
        ir.jmp(ctx, if_end)
    }

    ir.set_active_block(ctx, if_end)
}

gen_for :: proc(ctx: ^ir.Context, stmt: ^parser.For) {
    loop_condition := ir.add_block(ctx)
    loop_body := ir.add_block(ctx)
    loop_end := ir.add_block(ctx)

    ir.jmp(ctx, loop_condition)

    ir.set_active_block(ctx, loop_condition)
    condition := gen_expr(ctx, stmt.condition)
    ir.jeq(ctx, condition, loop_body, loop_end)

    ir.set_active_block(ctx, loop_body)
    gen_stmt(ctx, stmt.body)
    if !ir.is_current_block_terminated(ctx) {
        ir.jmp(ctx, loop_condition)
    }

    ir.set_active_block(ctx, loop_end)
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

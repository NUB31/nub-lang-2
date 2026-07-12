package main

import "core:fmt"
import "ir"
import "parser"

funcs: map[string]ir.OperandFunc
vars: map[string]ir.Operand

gen_program :: proc(ctx: ^ir.Context, program: ^parser.Program) {
    for func, i in program.funcs {
        funcs[func.name] = ir.OperandFunc { name = func.name }
    }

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
        case parser.StmtBlock: {
            gen_block(ctx, &it)
        }
        case parser.StmtIf: {
            gen_if(ctx, &it)
        }
        case parser.StmtFor:  {
            gen_for(ctx, &it)
        }
        case parser.StmtReturn: {
            ir.ret(ctx)
        }
        case parser.StmtCall: {
            func := gen_expr(ctx, it.func)
            parameters: [dynamic]ir.Operand
            for parameter in it.parameters {
                p := gen_expr(ctx, it.func)
                append(&parameters, p)
            }

            ir.call(ctx, func, parameters)
        }
        case parser.StmtVarDecl: {
            vars[it.name] = gen_expr(ctx, it.value)
        }
        case parser.StmtPrint: {
            parameters: [dynamic]ir.Operand
            value := gen_expr(ctx, it.value)
            append(&parameters, value)

            switch ir.get_operand_type(value) {
                case .U8:   ir.call(ctx, ir.OperandFunc { "_runtime_print_u8" }, parameters)
                case .U16:  ir.call(ctx, ir.OperandFunc { "_runtime_print_u16" }, parameters)
                case .U32:  ir.call(ctx, ir.OperandFunc { "_runtime_print_u32" }, parameters)
                case .U64:  ir.call(ctx, ir.OperandFunc { "_runtime_print_u64" }, parameters)
                case .I8:   ir.call(ctx, ir.OperandFunc { "_runtime_print_i8" }, parameters)
                case .I16:  ir.call(ctx, ir.OperandFunc { "_runtime_print_i16" }, parameters)
                case .I32:  ir.call(ctx, ir.OperandFunc { "_runtime_print_i32" }, parameters)
                case .I64:  ir.call(ctx, ir.OperandFunc { "_runtime_print_i64" }, parameters)
                case .F32:  ir.call(ctx, ir.OperandFunc { "_runtime_print_f32" }, parameters)
                case .F64:  ir.call(ctx, ir.OperandFunc { "_runtime_print_f64" }, parameters)
                case .Bool: ir.call(ctx, ir.OperandFunc { "_runtime_print_bool" }, parameters)
            }
        }
    }
}

gen_block :: proc(ctx: ^ir.Context, stmt: ^parser.StmtBlock) {
    for it in stmt.statements {
        gen_stmt(ctx, it)
    }
}

gen_if :: proc(ctx: ^ir.Context, stmt: ^parser.StmtIf) {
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

gen_for :: proc(ctx: ^ir.Context, stmt: ^parser.StmtFor) {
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

gen_expr :: proc(ctx: ^ir.Context, expr: ^parser.Expr) -> ir.Operand {
    switch &it in expr {
        case parser.ExprBoolLit:
            return cast(ir.OperandConst)it.value
        case parser.ExprNumberLit:
            return cast(ir.OperandConst)it.value
        case parser.ExprBinaryOp:
            return gen_binary_op(ctx, &it)
        case parser.ExprUnaryOp:
            return gen_unary_op(ctx, &it)
        case parser.ExprIdent:
            if it.name in vars {
                return vars[it.name]
            }

            if it.name in funcs {
                return funcs[it.name]
            }

            panic("gen_expr: unknown identifier")
    }

    panic("gen_expr: invalid expression")
}

gen_binary_op :: proc(ctx: ^ir.Context, expr: ^parser.ExprBinaryOp) -> ir.Operand {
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

gen_unary_op :: proc(ctx: ^ir.Context, expr: ^parser.ExprUnaryOp) -> ir.Operand {
    operand := gen_expr(ctx, expr.operand)

    switch expr.op {
        case .Neg: return ir.neg(ctx, operand)
        case .Not: return ir.not(ctx, operand)
    }

    fmt.panicf("gen_unary_op: invalid unary op %v", expr.op)
}

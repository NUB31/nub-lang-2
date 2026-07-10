#+feature dynamic-literals

package main

import "core:fmt"
import "ir"

main :: proc() {
	a: Expr = NumberLit { value = 35 }
	b: Expr = NumberLit { value = 34 }
	value: Expr = BinaryOp { left = &a, op = .Add, right = &b }
	body: Stmt = Block { statements = { Print { value = &value }, Return {} } }
	program := Program { funcs = { Func { body = &body, name = "main" } } }

	ctx: ir.Context
	gen_program(&ctx, &program)
	ir.dump_program(&ctx.program)
	ir.eval_program(&ctx.program)
}

gen_program :: proc(ctx: ^ir.Context, program: ^Program) {
	for &func in program.funcs {
		gen_func(ctx, &func)
	}
}

gen_func :: proc(ctx: ^ir.Context, func: ^Func) {
	ir.begin_func(ctx, func.name)
	gen_stmt(ctx, func.body)
}

gen_stmt :: proc(ctx: ^ir.Context, stmt: ^Stmt) {
	switch &it in stmt {
		case Block:
			gen_block(ctx, &it)
		case If:
			gen_if(ctx, &it)
		case Print:
			gen_print(ctx, &it)
		case Return:
			ir.ret(ctx)
	}
}

gen_block :: proc(ctx: ^ir.Context, stmt: ^Block) {
	for &it in stmt.statements {
		gen_stmt(ctx, &it)
	}
}

gen_if :: proc(ctx: ^ir.Context, stmt: ^If) {
	panic("gen_if: not implemented")
}

gen_print :: proc(ctx: ^ir.Context, stmt: ^Print) {
	ir.print(ctx, gen_expr(ctx, stmt.value))
}

gen_expr :: proc(ctx: ^ir.Context, expr: ^Expr) -> ir.Operand {
	switch &it in expr {
		case NumberLit:
			return ir.const_u64(it.value)
		case BinaryOp:
			return gen_binary_op(ctx, &it)
		case UnaryOp:
			return gen_unary_op(ctx, &it)
	}

	panic("gen_expr: invalid expression")
}

gen_binary_op :: proc(ctx: ^ir.Context, expr: ^BinaryOp) -> ir.Operand {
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

gen_unary_op :: proc(ctx: ^ir.Context, expr: ^UnaryOp) -> ir.Operand {
	operand := gen_expr(ctx, expr.operand)

	switch expr.op {
		case .Neg: return ir.neg(ctx, operand)
		case .Not: return ir.not(ctx, operand)
	}

	fmt.panicf("gen_unary_op: invalid unary op %v", expr.op)
}

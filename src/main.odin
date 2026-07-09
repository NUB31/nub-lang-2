package main

import "core:fmt"

main :: proc() {
    main_start: Block
    append(&main_start.instructions, i_call("hello"))
    main_start.terminator = ti_ret()

    main_func: Func
    main_func.blocks["start"] = main_start

    hello_start: Block
    append(&hello_start.instructions, i_print(o_u64(69)))
    hello_start.terminator = ti_ret()

    hello_func: Func
    hello_func.blocks["start"] = hello_start

    program: Program
    program.funcs["main"] = main_func
    program.funcs["hello"] = hello_func

    dump_program(&program)
    eval_program(&program)
}

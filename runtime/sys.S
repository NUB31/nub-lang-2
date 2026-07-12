.intel_syntax noprefix

.global _runtime_syscall_0
_runtime_syscall_0:
    mov rax, rdi
    syscall
    ret

.global _runtime_syscall_1
_runtime_syscall_1:
    mov rax, rdi
    mov rdi, rsi
    syscall
    ret

.global _runtime_syscall_2
_runtime_syscall_2:
    mov rax, rdi
    mov rdi, rsi
    mov rsi, rdx
    syscall
    ret

.global _runtime_syscall_3
_runtime_syscall_3:
    mov rax, rdi
    mov rdi, rsi
    mov rsi, rdx
    mov rdx, rcx
    syscall
    ret

.global _runtime_syscall_4
_runtime_syscall_4:
    mov rax, rdi
    mov rdi, rsi
    mov rsi, rdx
    mov rdx, rcx
    mov r10, r8
    syscall
    ret

.global _runtime_syscall_5
_runtime_syscall_5:
    mov rax, rdi
    mov rdi, rsi
    mov rsi, rdx
    mov rdx, rcx
    mov r10, r8
    mov r8, r9
    syscall
    ret

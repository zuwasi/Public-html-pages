# pricing_hot_loop_fixed.s — the same code with every defect corrected.

    .intel_syntax noprefix
    .text
    .globl price_update

# Timer tick handler.
timer_isr:
    pushfq                     # FIX: save flags, the handler modifies them
    push rax
    mov rax, ticks[rip]
    inc rax
    mov ticks[rip], rax
    pop rax
    popfq
    iretq                      # FIX: IRETQ restores EFLAGS in 64-bit mode

# price_update: normalize the table, then walk it applying the discount.
price_update:
    push rbp
    mov rbp, rsp
    push rbx                   # FIX: callee-saved register, save it first

    lea rbx, prices[rip]       # FIX: symbol address, not a hardcoded immediate
    mov qword ptr [rbx], 1

    cld                        # FIX: explicit direction before REP
    rep movsq

    xor edx, edx               # FIX: zero EDX before DIV
    div rcx

    call walk                  # FIX: explicit call, no fall-through
    pop rbx                    # FIX: restore callee-saved register
    pop rbp
    ret

# walk: apply the discount to each price.
walk:
    mov ecx, edi               # FIX: initialize the loop counter
loop_body:
    xor eax, eax               # FIX: clear via xor, not a no-op shift by 64
    add qword ptr [rsi], rax
    dec ecx
    jnz loop_body
    ret                        # FIX: explicit return

finalize:
    push rbp
    mov rbp, rsp
    pop rbp
    ret

    .data
ticks: .quad 0
prices: .quad 0

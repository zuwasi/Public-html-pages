# pricing_hot_loop.s — hand-written x86-64 hot-loop code with planted defects.
# GNU as, .intel_syntax noprefix. The LinkedIn "4 red flags" post audits this
# kind of file by eye; every defect below is one a static analyzer can catch.

    .intel_syntax noprefix
    .text
    .globl price_update

# Timer tick handler.
timer_isr:
    push rax
    mov rax, ticks[rip]
    inc rax
    mov ticks[rip], rax
    pop rax
    ret                        # DEFECT: RET in ISR, must be IRETQ

# price_update: normalize the table, then walk it applying the discount.
price_update:
    push rbp
    mov rbp, rsp

    mov rbx, 0xDEADBEEF        # DEFECT: hardcoded address as immediate
    mov qword ptr [rbx], 1     # store through the wild pointer

    rep movsq                  # DEFECT: REP string op without CLD/STD

    div rcx                    # DEFECT: DIV without zeroing RDX first

    loop walk                  # DEFECT: LOOP with ECX never initialized

# walk: apply the discount to each price.
walk:
    shl rax, 64                # DEFECT: shift by 64 masks to 0 (no-op)
    add qword ptr [rsi], rax
    pop rdi                    # DEFECT: popped rdi, nothing pushed (imbalance)
                               # DEFECT: missing ret -> falls through

finalize:
    push rbp
    mov rbp, rsp
    pop rbp
    ret

    .data
ticks: .quad 0

/* DOS real-mode experiment: signed overflow transfers control through INT 4. */
#include <dos.h>
#include <stdio.h>

typedef void (__interrupt __far *vector4_t)(void);
static volatile unsigned char hits;

static void __interrupt __far capture_overflow(void)
{
    ++hits;
}

/* Open Watcom C inline assembler: input AL/BL, result AL.
 * The INT 4 routine preserves registers and returns by IRET.
 */
static unsigned char add_and_check(unsigned char, unsigned char);
#pragma aux add_and_check = "add al, bl" "into" parm [al] [bl] value [al] modify exact [ax]

int main(void)
{
    static const unsigned char tests[][4] = {
        {0x7f, 0x01, 0x80, 1},
        {0x80, 0xff, 0x7f, 1},
        {0xff, 0x01, 0x00, 0},
        {0x28, 0x02, 0x2a, 0}
    };
    static const char *const names[] = {"positive", "negative", "carry-only", "ordinary"};
    unsigned char actual[sizeof(tests) / sizeof(tests[0])];
    unsigned char calls[sizeof(tests) / sizeof(tests[0])];
    vector4_t original;
    unsigned i;
    int status = 0;

    original = _dos_getvect(4);
    _dos_setvect(4, capture_overflow);
    if (_dos_getvect(4) != capture_overflow) {
        _dos_setvect(4, original);
        puts("FAIL: INT 4 handler was not installed");
        return 3;
    }
    for (i = 0; i < sizeof(tests) / sizeof(tests[0]); ++i) {
        unsigned char before = hits;
        actual[i] = add_and_check(tests[i][0], tests[i][1]);
        calls[i] = (unsigned char)(hits - before);
        if (actual[i] != tests[i][2] || calls[i] != tests[i][3])
            status = 1;
    }
    _dos_setvect(4, original);
    if (_dos_getvect(4) != original)
        status = 2;
    for (i = 0; i < sizeof(tests) / sizeof(tests[0]); ++i)
        printf("%s: %02X + %02X = %02X, INT4=%u\n", names[i],
               (unsigned)tests[i][0], (unsigned)tests[i][1],
               (unsigned)actual[i], (unsigned)calls[i]);
    if (status == 0)
        puts("PASS: INT 4 restored");
    else
        printf("FAIL: %d\n", status);
    return status;
}

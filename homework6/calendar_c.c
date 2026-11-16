#include <stdio.h>

static const unsigned month_days[12] = {
    31,28,31,30,31,30,31,31,30,31,30,31
};
static const char *const month_names[12] = {
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
};

unsigned is_leap(unsigned year)
{
    return year % 400 == 0 || (year % 4 == 0 && year % 100 != 0);
}

unsigned days_in_month(unsigned year, unsigned month)
{
    return month_days[month - 1] + (month == 2 && is_leap(year));
}

unsigned first_weekday(unsigned year, unsigned month)
{
    unsigned weekday = 1;
    unsigned y, m;
    for (y = 1900; y < year; ++y) {
        weekday = (weekday + 365 + is_leap(y)) % 7;
    }
    for (m = 1; m < month; ++m) {
        weekday = (weekday + days_in_month(year, m)) % 7;
    }
    return weekday;
}

void print_calendar(unsigned year, unsigned month)
{
    unsigned column = first_weekday(year, month);
    unsigned days = days_in_month(year, month);
    unsigned day, i;
    printf("%u %s\n", year, month_names[month - 1]);
    puts("Su Mo Tu We Th Fr Sa");
    for (i = 0; i < column; ++i) {
        printf("   ");
    }
    for (day = 1; day <= days; ++day) {
        printf("%2u", day);
        ++column;
        if (column == 7 || day == days) {
            putchar('\n');
            if (column == 7) {
                column = 0;
            }
        } else {
            putchar(' ');
        }
    }
}

int main(void)
{
    unsigned year, month;
    printf("Please input year (1900-2099): ");
    scanf("%u", &year);
    putchar('\n');
    printf("Please input month (1-12): ");
    scanf("%u", &month);
    printf("\n\n");
    print_calendar(year, month);
    return 0;
}

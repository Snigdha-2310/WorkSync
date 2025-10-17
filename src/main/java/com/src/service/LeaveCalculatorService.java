package com.src.service;

import java.time.LocalDate;
import java.time.YearMonth;
import java.util.Set;

public class LeaveCalculatorService {
    /**
     * Compute working days for a user within YearMonth ym, respecting joinDate, weekends, and holidays set.
     * joinDate may be null.
     */
    public int computeWorkingDays(java.time.LocalDate joinDate, YearMonth ym, Set<LocalDate> holidays) {
        LocalDate start = ym.atDay(1);
        LocalDate end = ym.atEndOfMonth();
        if (joinDate != null && joinDate.isAfter(end)) return 0;
        if (joinDate != null && joinDate.isAfter(start)) start = joinDate;
        int count = 0;
        for (LocalDate d = start; !d.isAfter(end); d = d.plusDays(1)) {
            if (d.getDayOfWeek().getValue() >= 6) continue;
            if (holidays != null && holidays.contains(d)) continue;
            count++;
        }
        return count;
    }
}
package com.src.dao;

import java.time.LocalDate;
import java.time.YearMonth;
import java.util.List;

import com.src.model.Leave;
import com.src.model.User;

public interface LeaveDaoInterface {
    boolean createUser(User u);
    User validateUser(String username, String password, String role);
    boolean createLeave(Leave l);
    boolean applyLeave(Leave l);
    int countApprovedLeavesThisMonth(String empId);
    int getMonthlyLeaves(String empId);
    boolean updateMonthlyLeaves(String empId, int newVal);
    List<Leave> getPendingLeaves();
    boolean updateLeaveStatus(long leaveId, String status, String adminName);
    List<User> getAllEmployees();
    List<Leave> getLeavesForEmployee(String empId);

    // ✅ Modified this method to return Leave (or null) for detailed overlap check
    Leave getOverlappingLeave(String empId, LocalDate startDate, LocalDate endDate);
    // Kept for backward compatibility in some code paths
    boolean isLeaveAlreadyApplied(String empId, LocalDate startDate, LocalDate endDate);

    // new methods:
    List<LocalDate> getHolidaysForRange(LocalDate start, LocalDate end);
    int countApprovedLeaveDaysInMonth(String empId, YearMonth ym);
    int getPaidLeavesPerMonth(String empId);
    boolean addHoliday(LocalDate date, String desc);
    List<LocalDate> getHolidaysForMonth(int year, int month);
    boolean updateUserMonthlyLeaves(String empId, int newVal);
    int sumPaidExemptDaysInMonth(String empId, YearMonth ym);
    int getUserBaseSalary(String empId);
    int getUserDeduction(String empId);
    List<Leave> getLeavesForEmployeeInMonth(String empId, YearMonth ym);
    String getSetting(String key);
    boolean setNotification(String empId, String msg);
    String getAndClearNotification(String empId);
}
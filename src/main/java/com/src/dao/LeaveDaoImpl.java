package com.src.dao;

import java.sql.Connection;
import java.sql.Date; // <-- keep this only
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import com.src.model.Leave;
import com.src.model.User;


public class LeaveDaoImpl implements LeaveDaoInterface {

    // ------------------ existing methods (createUser etc) ------------------
    @Override
    public boolean createUser(User u) {
        String sql = "INSERT INTO users(emp_id, name, username, password, role, monthly_leaves, joining_date, base_salary, deduction_per_leave) VALUES(?,?,?,?,?,?,?,?,?)";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, u.getEmpId());
            ps.setString(2, u.getName());
            ps.setString(3, u.getUsername());
            ps.setString(4, u.getPassword());
            ps.setString(5, u.getRole());
            ps.setInt(6, u.getMonthlyLeaves() > 0 ? u.getMonthlyLeaves() : Integer.parseInt(getSetting("PAID_LEAVES_PER_MONTH")));
            if (u.getJoiningDate() != null) ps.setDate(7, Date.valueOf(u.getJoiningDate())); else ps.setDate(7, null);
            ps.setInt(8, u.getBaseSalary() > 0 ? u.getBaseSalary() : 60000);
            ps.setInt(9, u.getDeductionPerLeave() > 0 ? u.getDeductionPerLeave() : 500);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // validate user: username + password + role
    @Override
    public User validateUser(String username, String password, String role) {
        String sql = "SELECT emp_id, name, username, password, role, monthly_leaves, joining_date, base_salary, deduction_per_leave FROM users WHERE LOWER(TRIM(username)) = LOWER(TRIM(?)) AND TRIM(password) = TRIM(?) AND UPPER(TRIM(role)) = UPPER(TRIM(?))";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, role);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                User user = new User();
                user.setEmpId(rs.getString("emp_id"));
                user.setName(rs.getString("name"));
                user.setUsername(rs.getString("username"));
                user.setPassword(rs.getString("password"));
                user.setRole(rs.getString("role"));
                user.setMonthlyLeaves(rs.getInt("monthly_leaves"));
                Date jd = rs.getDate("joining_date");
                if (jd != null) user.setJoiningDate(jd.toLocalDate());
                user.setBaseSalary(rs.getInt("base_salary"));
                user.setDeductionPerLeave(rs.getInt("deduction_per_leave"));
                return user;
            } else {
                System.out.println("❌ No match found for username=" + username + ", role=" + role);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public boolean createLeave(Leave l) {
        String sql = "INSERT INTO leaves(emp_id, start_date, end_date, reason, status, leave_type, paid_exempt_days, applied_on) VALUES(?,?,?,?,?,?,?,sysdate)";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, l.getEmpId());
            ps.setDate(2, Date.valueOf(l.getStartDate()));
            ps.setDate(3, Date.valueOf(l.getEndDate()));
            ps.setString(4, l.getReason());
            ps.setString(5, "PENDING");
            ps.setString(6, l.getLeaveType());
            ps.setInt(7, l.getPaidExemptDays());
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
 // ✅ Wrapper method for backward compatibility
    public boolean applyLeave(Leave l) {
        return createLeave(l);
    }
 
     

    // counts approved leave requests (days) in current month - legacy name still used
    @Override
    public int countApprovedLeavesThisMonth(String empId) {
        return countApprovedLeaveDaysInMonth(empId, YearMonth.now());
    }

    @Override
    public int getMonthlyLeaves(String empId) {
        String sql = "SELECT NVL(monthly_leaves, ?) AS ml FROM users WHERE emp_id = ?";
        int fallback = Integer.parseInt(getSetting("PAID_LEAVES_PER_MONTH"));
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, fallback);
            ps.setString(2, empId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt("ml");
        } catch (SQLException e) { e.printStackTrace(); }
        return fallback;
    }

    @Override
    public boolean updateMonthlyLeaves(String empId, int newVal) {
        String sql = "UPDATE users SET monthly_leaves = ? WHERE emp_id = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, newVal);
            ps.setString(2, empId);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public List<Leave> getPendingLeaves() {
        List<Leave> list = new ArrayList<>();
        String sql = "SELECT id, emp_id, start_date, end_date, reason, applied_on, leave_type FROM leaves WHERE status = 'PENDING' ORDER BY applied_on";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Leave l = new Leave();
                l.setId(rs.getLong("id"));
                l.setEmpId(rs.getString("emp_id"));
                l.setStartDate(rs.getDate("start_date").toLocalDate());
                l.setEndDate(rs.getDate("end_date").toLocalDate());
                l.setReason(rs.getString("reason"));
                l.setAppliedOn(rs.getDate("applied_on").toLocalDate());
                l.setLeaveType(rs.getString("leave_type"));
                list.add(l);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public boolean updateLeaveStatus(long leaveId, String status, String adminName) {
        String sql = "UPDATE leaves SET status = ?, approved_by = ? WHERE id = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, adminName);
            ps.setLong(3, leaveId);
            int updated = ps.executeUpdate();
            if (updated == 1) {
                // set notification (REQUIRED CHANGE)
                String empSql = "SELECT emp_id, start_date, end_date, leave_type FROM leaves WHERE id = ?";
                try (PreparedStatement ps2 = con.prepareStatement(empSql)) {
                    ps2.setLong(1, leaveId);
                    ResultSet rs = ps2.executeQuery();
                    if (rs.next()) {
                        String empId = rs.getString("emp_id");
                        LocalDate sd = rs.getDate("start_date").toLocalDate(); 
                        LocalDate ed = rs.getDate("end_date").toLocalDate();
                        String type = rs.getString("leave_type");
                        // Customized notification message
                        String msg = "Your **" + type + "** leave from " + sd + " to " + ed + " has been **" + status.toUpperCase() + "** by Admin.";
                        setNotification(empId, msg);
                    }
                }
            }
            return updated == 1;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }
    
    // REQUIRED CHANGE: New method to get overlapping leave object and status
    @Override
    public Leave getOverlappingLeave(String empId, LocalDate startDate, LocalDate endDate) {
        String sql = "SELECT id, status, start_date, end_date FROM leaves WHERE emp_id = ? AND status != 'REJECTED' AND (" +
                     "(? BETWEEN start_date AND end_date) OR " +
                     "(? BETWEEN start_date AND end_date) OR " +
                     "(start_date BETWEEN ? AND ?) OR " +
                     "(end_date BETWEEN ? AND ?))";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ps.setDate(2, Date.valueOf(startDate));
            ps.setDate(3, Date.valueOf(endDate));
            ps.setDate(4, Date.valueOf(startDate));
            ps.setDate(5, Date.valueOf(endDate));
            ps.setDate(6, Date.valueOf(startDate));
            ps.setDate(7, Date.valueOf(endDate));

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Leave l = new Leave();
                l.setId(rs.getLong("id"));
                l.setStatus(rs.getString("status"));
                l.setStartDate(rs.getDate("start_date").toLocalDate());
                l.setEndDate(rs.getDate("end_date").toLocalDate());
                return l;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
    
    // Original method now calls the new method for compatibility
    @Override
    public boolean isLeaveAlreadyApplied(String empId, LocalDate startDate, LocalDate endDate) {
        return getOverlappingLeave(empId, startDate, endDate) != null;
    }
    
    
    
    
    

    @Override
    public List<User> getAllEmployees() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT emp_id, name, username, monthly_leaves, joining_date, base_salary, deduction_per_leave FROM users WHERE role = 'EMPLOYEE' ORDER BY emp_id";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                User u = new User();
                u.setEmpId(rs.getString("emp_id"));
                u.setName(rs.getString("name"));
                u.setUsername(rs.getString("username"));
                u.setMonthlyLeaves(rs.getInt("monthly_leaves"));
                Date jd = rs.getDate("joining_date");
                if (jd != null) u.setJoiningDate(jd.toLocalDate());
                u.setBaseSalary(rs.getInt("base_salary"));
                u.setDeductionPerLeave(rs.getInt("deduction_per_leave"));
                list.add(u);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public List<Leave> getLeavesForEmployee(String empId) {
        List<Leave> list = new ArrayList<>();
        String sql = "SELECT id, start_date, end_date, reason, status, applied_on, approved_by, leave_type, paid_exempt_days FROM leaves WHERE emp_id = ? ORDER BY applied_on DESC";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Leave l = new Leave();
                l.setId(rs.getLong("id"));
                l.setEmpId(empId);
                l.setStartDate(rs.getDate("start_date").toLocalDate());
                l.setEndDate(rs.getDate("end_date").toLocalDate());
                l.setReason(rs.getString("reason"));
                l.setStatus(rs.getString("status"));
                if (rs.getDate("applied_on") != null) l.setAppliedOn(rs.getDate("applied_on").toLocalDate());
                l.setApprovedBy(rs.getString("approved_by"));
                l.setLeaveType(rs.getString("leave_type"));
                l.setPaidExemptDays(rs.getInt("paid_exempt_days"));
                list.add(l);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    // ----------------- New methods for holidays & calculations -----------------

    /**
     * Helper method to check if a holiday already exists on a given date.
     * @param date The date to check.
     * @return true if a holiday exists, false otherwise.
     */
    private boolean isHolidayAlreadySet(LocalDate date) {
        String sql = "SELECT 1 FROM holidays WHERE holiday_date = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(date));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return true; // Assume true on error to prevent duplicates
        }
    }


    @Override
    public boolean addHoliday(LocalDate date, String desc) {
        // CRITICAL: Check for duplicate holiday before insertion
        if (isHolidayAlreadySet(date)) {
            System.out.println("❌ Holiday already set for " + date);
            return false;
        }

        String sql = "INSERT INTO holidays(holiday_date, description) VALUES(?,?)";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(date));
            ps.setString(2, desc);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return false;
    }
    
    
    /**
     * NEW METHOD required for date picker disabling across all future months.
     * Fetches all holidays starting from the current date.
     * @return A list of LocalDate objects representing all upcoming and current holidays.
     */
    public List<LocalDate> getAllDistinctHolidays() {
        List<LocalDate> holidays = new ArrayList<>();
        // Oracle SQL for current date check:
        String sql = "SELECT DISTINCT holiday_date FROM holidays WHERE holiday_date >= TRUNC(sysdate) ORDER BY holiday_date ASC";
        try (Connection con = DBUtil.getConnection(); 
             PreparedStatement ps = con.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                holidays.add(rs.getDate("holiday_date").toLocalDate());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return holidays;
    }


    @Override
    public List<LocalDate> getHolidaysForRange(LocalDate start, LocalDate end) {
        List<LocalDate> list = new ArrayList<>();
        String sql = "SELECT holiday_date FROM holidays WHERE holiday_date BETWEEN ? AND ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(start));
            ps.setDate(2, Date.valueOf(end));
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(rs.getDate("holiday_date").toLocalDate());
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public int countApprovedLeaveDaysInMonth(String empId, YearMonth ym) {
        LocalDate startOfMonth = ym.atDay(1);
        LocalDate endOfMonth = ym.atEndOfMonth();
        String sql = "SELECT start_date, end_date, paid_exempt_days FROM leaves WHERE emp_id = ? AND status = 'APPROVED' AND NOT (end_date < ? OR start_date > ?)";
        int days = 0;
        int exemptSum = 0; // This variable is not used in the return but is part of original code logic
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ps.setDate(2, Date.valueOf(startOfMonth));
            ps.setDate(3, Date.valueOf(endOfMonth));
            ResultSet rs = ps.executeQuery();
            Set<LocalDate> holidays = new HashSet<>(getHolidaysForRange(startOfMonth, endOfMonth));
            while (rs.next()) {
                LocalDate s = rs.getDate("start_date").toLocalDate();
                LocalDate e = rs.getDate("end_date").toLocalDate();
                int paidExempt = rs.getInt("paid_exempt_days");
                if (s.isBefore(startOfMonth)) s = startOfMonth;
                if (e.isAfter(endOfMonth)) e = endOfMonth;
                for (LocalDate d = s; !d.isAfter(e); d = d.plusDays(1)) {
                    int dow = d.getDayOfWeek().getValue();
                    if (dow >= 6) continue;
                    if (holidays.contains(d)) continue;
                    days++;
                }
                exemptSum += paidExempt;
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return days;
    }

    @Override
    public int getPaidLeavesPerMonth(String empId) {
        return getMonthlyLeaves(empId); // uses monthly_leaves
    }

    @Override
    public List<LocalDate> getHolidaysForMonth(int year, int month) {
        YearMonth ym = YearMonth.of(year, month);
        return getHolidaysForRange(ym.atDay(1), ym.atEndOfMonth());
    }

    @Override
    public boolean updateUserMonthlyLeaves(String empId, int newVal) {
        return updateMonthlyLeaves(empId, newVal);
    }

    @Override
    public int sumPaidExemptDaysInMonth(String empId, YearMonth ym) {
        LocalDate start = ym.atDay(1), end = ym.atEndOfMonth();
        String sql = "SELECT paid_exempt_days FROM leaves WHERE emp_id = ? AND status = 'APPROVED' AND NOT (end_date < ? OR start_date > ?)";
        int sum = 0;
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ps.setDate(2, Date.valueOf(start));
            ps.setDate(3, Date.valueOf(end));
            ResultSet rs = ps.executeQuery();
            while (rs.next()) sum += rs.getInt("paid_exempt_days");
        } catch (SQLException e) { e.printStackTrace(); }
        return sum;
    }

    @Override
    public int getUserBaseSalary(String empId) {
        String sql = "SELECT NVL(base_salary, 60000) as bs FROM users WHERE emp_id = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt("bs");
        } catch (SQLException e) { e.printStackTrace(); }
        return 60000;
    }

    @Override
    public int getUserDeduction(String empId) {
        String sql = "SELECT NVL(deduction_per_leave, 500) as ded FROM users WHERE emp_id = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt("ded");
        } catch (SQLException e) { e.printStackTrace(); }
        return 500;
    }

    @Override
    public List<Leave> getLeavesForEmployeeInMonth(String empId, YearMonth ym) {
        List<Leave> list = new ArrayList<>();
        LocalDate start = ym.atDay(1);
        LocalDate end = ym.atEndOfMonth();
        String sql = "SELECT id, start_date, end_date, reason, status, applied_on, approved_by, leave_type, paid_exempt_days FROM leaves WHERE emp_id = ? AND NOT (end_date < ? OR start_date > ?) ORDER BY applied_on DESC";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ps.setDate(2, Date.valueOf(start));
            ps.setDate(3, Date.valueOf(end));
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Leave l = new Leave();
                l.setId(rs.getLong("id"));
                l.setEmpId(empId);
                l.setStartDate(rs.getDate("start_date").toLocalDate());
                l.setEndDate(rs.getDate("end_date").toLocalDate());
                l.setReason(rs.getString("reason"));
                l.setStatus(rs.getString("status"));
                if (rs.getDate("applied_on") != null) l.setAppliedOn(rs.getDate("applied_on").toLocalDate());
                l.setApprovedBy(rs.getString("approved_by"));
                l.setLeaveType(rs.getString("leave_type"));
                l.setPaidExemptDays(rs.getInt("paid_exempt_days"));
                list.add(l);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public String getSetting(String key) {
        String sql = "SELECT setting_value FROM settings WHERE setting_key = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, key);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getString("setting_value");
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    @Override
    public boolean setNotification(String empId, String msg) {
        String sql = "UPDATE users SET last_notification = ? WHERE emp_id = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, msg);
            ps.setString(2, empId);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public String getAndClearNotification(String empId) {
        String selectSql = "SELECT last_notification FROM users WHERE emp_id = ?";
        String clearSql = "UPDATE users SET last_notification = NULL WHERE emp_id = ?";
        try (Connection con = DBUtil.getConnection(); PreparedStatement ps = con.prepareStatement(selectSql)) {
            ps.setString(1, empId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String msg = rs.getString("last_notification");
                try (PreparedStatement ps2 = con.prepareStatement(clearSql)) {
                    ps2.setString(1, empId);
                    ps2.executeUpdate();
                }
                return msg;
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }
}
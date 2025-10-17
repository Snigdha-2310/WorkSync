<%@ page contentType="text/html;charset=UTF-8" language="java" session="true" %>
<%@ page import="com.src.model.User, com.src.dao.LeaveDaoImpl, java.time.YearMonth, java.util.Set, java.time.LocalDate, java.util.List, java.util.Map, java.util.HashMap" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("index.jsp"); return; }

    LeaveDaoImpl dao = new LeaveDaoImpl();
    java.time.YearMonth ym = YearMonth.now();
    int approvedDays = dao.countApprovedLeaveDaysInMonth(user.getEmpId(), ym);
    int paidAllowed = dao.getPaidLeavesPerMonth(user.getEmpId());
    int exempt = dao.sumPaidExemptDaysInMonth(user.getEmpId(), ym);
    int deductable = Math.max(0, approvedDays - paidAllowed - exempt);
    int deductionPer = dao.getUserDeduction(user.getEmpId());
    int deductionAmount = deductable * deductionPer;
    int baseSalary = dao.getUserBaseSalary(user.getEmpId());
    int salaryFinal = baseSalary - deductionAmount;
    
    // working days (respect join date)
    java.time.LocalDate join = user.getJoiningDate();
    java.time.YearMonth thisYm = YearMonth.now();
    java.time.LocalDate start = thisYm.atDay(1);
    java.time.LocalDate end = java.time.LocalDate.now();
    if (join != null && join.isAfter(end)) start = end;
    if (join != null && join.isAfter(start)) start = join;
    java.util.Set<java.time.LocalDate> holidaysSet = new java.util.HashSet<>(dao.getHolidaysForRange(start, end));
    int workingDays = 0;
    for (java.time.LocalDate d = start; !d.isAfter(end); d = d.plusDays(1)) {
        int dow = d.getDayOfWeek().getValue();
        if (dow >= 6) continue;
        if (holidaysSet.contains(d)) continue;
        workingDays++;
    }

    int totalApplied = dao.getLeavesForEmployeeInMonth(user.getEmpId(), ym).size();
    int totalApproved = (int) dao.getLeavesForEmployeeInMonth(user.getEmpId(), ym).stream().filter(l -> "APPROVED".equalsIgnoreCase(l.getStatus())).count();
    int totalRejected = (int) dao.getLeavesForEmployeeInMonth(user.getEmpId(), ym).stream().filter(l -> "REJECTED".equalsIgnoreCase(l.getStatus())).count();

    // REQUIRED CHANGE: Use session attribute for notification
    String notification = (String) session.getAttribute("leaveNotification");
    if (notification != null) {
        session.removeAttribute("leaveNotification"); // Clear after reading
    }
    String welcome = (String) session.getAttribute("welcomeMessage");

    // FIX: Define conditional color using a variable outside the output expression.
    String deductibleColor = (deductable > 0) ? "#b91c1c" : "#047857";

    // REQUIRED CHANGE: Logic for Holidays section for employee dashboard
    java.time.LocalDate now = java.time.LocalDate.now();
    List<java.time.LocalDate> holidays = dao.getHolidaysForMonth(now.getYear(), now.getMonthValue());
    Map<java.time.LocalDate, String> holidayDetails = new java.util.HashMap<>();
    try (java.sql.Connection con = com.src.dao.DBUtil.getConnection();
         java.sql.PreparedStatement ps = con.prepareStatement("SELECT holiday_date, description FROM holidays WHERE EXTRACT(YEAR FROM holiday_date)=? AND EXTRACT(MONTH FROM holiday_date)=? ORDER BY holiday_date ASC")) {
        ps.setInt(1, now.getYear());
        ps.setInt(2, now.getMonthValue());
        java.sql.ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            holidayDetails.put(rs.getDate("holiday_date").toLocalDate(), rs.getString("description"));
        }
    } catch(Exception e){ e.printStackTrace(); }
    java.util.Collections.sort(holidays, java.util.Comparator.naturalOrder());
%>
<!DOCTYPE html>
<html>
<head>
  <title>Employee Dashboard</title>
  <link rel="stylesheet" href="css/style.css">
  <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
  <script src="js/app.js"></script>
</head>
<body>
  <div class="employee-top-actions">
    <a href="applyLeave.jsp" class="btn btn-apply">Apply for Leave</a>
    <a href="logout" class="btn btn-logout">Logout</a>
  </div>
  
  <div class="container">
    <h2>Welcome, <%= user.getName() %>!</h2>

    <%-- REQUIRED CHANGE: Display Notification at the top --%>
    <% if (notification != null) { %>
      <div class="card" style="background-color: #fff3cd; color: #856404; border-color: #ffeeba; padding: 15px; margin-bottom: 20px;">
        <p style="margin: 0;">📢 <%= notification.replace("**", "<b>").replace("**", "</b>") %></p>
      </div>
    <% } %>

    <div class="summary-grid" style="display: flex; gap: 20px; flex-wrap: wrap;">
      
      <div class="card" style="flex-grow: 1; min-width: 250px; background:#f0f9ff; border: 1px solid #bfdbfe;">
        <h3 style="border:none;">Leave Summary (This Month)</h3>
        <p><b>Working Days (till date):</b> <%= workingDays %></p>
        <p><b>Leaves applied:</b> <%= totalApplied %></p>
        <p><b>Leaves approved:</b> <%= totalApproved %></p>
        <p><b>Leaves rejected:</b> <%= totalRejected %></p>
      </div>

      <div class="card" style="flex-grow: 1; min-width: 250px; background:#eff6ff; border: 1px solid #bfdbfe;">
        <h3 style="border:none;">Entitlement & Deduction</h3>
        <p><b>Paid Leaves Allowed:</b> <%= paidAllowed %></p>
        <p><b>Exempt Days (Maternity/Paternity):</b> <%= exempt %></p>
        
        <p><b>Deductible Days:</b> <span style="font-weight: bold;
color: <%= deductibleColor %>;"><%= deductable %></span></p>
      </div>

      <%-- REQUIRED CHANGE: Holidays Section --%>
      <div class="card" style="flex-grow: 1; min-width: 250px; background:#f0fdf4; border: 1px solid #d9f99d;">
        <h3 style="border:none;">Holidays This Month (<%= now.getMonth().getDisplayName(java.time.format.TextStyle.FULL, java.util.Locale.ENGLISH) %>)</h3>
        <% if (holidays.isEmpty()) { %>
            <p>No official holidays set for this month.</p>
        <% } else { %>
            <ul style="list-style-type: disc; padding-left: 20px;">
                <% for (java.time.LocalDate h : holidays) { %>
                    <li style="margin-bottom: 5px;">
                        **<%= h %>** - <%= holidayDetails.get(h) %>
                    </li>
                <% } %>
            </ul>
        <% } %>
      </div>
    </div>
    
    <div class="card wide-card">
      <h3 class="salary-header">Salary Impact (Provisional)</h3>
      <div class="salary-details">
        <p><b>Base Salary:</b> ₹<%= baseSalary %></p>
        <p><b>Deduction Per Day:</b> ₹<%= deductionPer %></p>
        <p><b>Total Deduction:</b> ₹<%= deductionAmount %></p>
        <p class="final-salary-tag"><b>Final Salary:</b> ₹<%= salaryFinal %></p>
      </div>
    </div>

    <div class="card">
      <h3>Leaves this month</h3>
      <table border="1" cellpadding="6" cellspacing="0">
        <tr><th>Start</th><th>End</th><th>Type</th><th>Status</th><th>Approved By</th></tr>
        <%
          java.util.List<com.src.model.Leave> list = dao.getLeavesForEmployeeInMonth(user.getEmpId(), YearMonth.now());
          for (com.src.model.Leave lv : list) {
             String statusClass = "";
             String status 
= lv.getStatus() == null ? "" : lv.getStatus().trim().toUpperCase();
             if ("APPROVED".equals(status)) statusClass = "status-approved";
             else if ("REJECTED".equals(status)) statusClass = "status-rejected";
             else statusClass = "status-pending";
        %>
          <tr>
            <td><%= lv.getStartDate() %></td>
            <td><%= lv.getEndDate() %></td>
            <td><%= lv.getLeaveType() %></td>
            <td><span class="status <%= statusClass %>"><%= status %></span></td>
            <%
            String approvedByDisplayName = "-";
            
            // Check if the leave is not PENDING
            if(!("PENDING".equalsIgnoreCase(lv.getStatus()))) {
                String approvedBy = lv.getApprovedBy();
                
                // CRITICAL FIX: If approvedBy is NOT empty, we display "Administrator". 
                // We assume any successful approval means the action was done by an Administrator.
                if (approvedBy != null && !approvedBy.trim().isEmpty()) {
                    approvedByDisplayName = "Administrator";
                }
            }
            %>
            <td><%= approvedByDisplayName %></td>
          </tr>
        <% } %>
      </table>
    </div>
  </div>
</body>
</html>

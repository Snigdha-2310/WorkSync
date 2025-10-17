<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    java.util.List<com.src.model.Leave> leaves =
        (java.util.List<com.src.model.Leave>) request.getAttribute("leaves");
    int approvedDays = (Integer) request.getAttribute("approvedDays");
    int paidLeaves = (Integer) request.getAttribute("paidLeaves");
    int exemptDays = (Integer) request.getAttribute("exemptDays");
    int deductable = (Integer) request.getAttribute("deductableDays");
    int deductionAmount = (Integer) request.getAttribute("deductionAmount");
    int salaryFinal = (Integer) request.getAttribute("salaryFinal");
    int year = (Integer) request.getAttribute("year");
    int month = (Integer) request.getAttribute("month");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Employee Leaves - <%= month %>/<%= year %></title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <h2>Leaves Summary — <%= month %>/<%= year %></h2>

        <div class="card">
            <p>✅ <strong>Approved Days:</strong> <%= approvedDays %></p>
            <p>🎯 <strong>Paid Leaves Allowed:</strong> <%= paidLeaves %></p>
            <p>🌿 <strong>Exempted Days:</strong> <%= exemptDays %></p>
            <p>💸 <strong>Deductable Days:</strong> <%= deductable %></p>
        </div>

        <div class="card">
            <p>🧾 <strong>Deduction Amount:</strong> ₹<%= deductionAmount %></p>
            <p>💰 <strong>Final Salary:</strong> ₹<%= salaryFinal %></p>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Start Date</th>
                    <th>End Date</th>
                    <th>Leave Type</th>
                    <th>Status</th>
                    <th>Exempt Days</th>
                </tr>
            </thead>
            <tbody>
                <% if (leaves != null && !leaves.isEmpty()) {
                       for (com.src.model.Leave l : leaves) {
                           String statusClass = "";
                           String status = l.getStatus() == null ? "" : l.getStatus().trim().toUpperCase();
                           if ("APPROVED".equals(status)) statusClass = "approved";
                           else if ("REJECTED".equals(status)) statusClass = "rejected";
                           else statusClass = "pending";
                %>
                <tr>
                    <td><%= l.getStartDate() %></td>
                    <td><%= l.getEndDate() %></td>
                    <td><%= l.getLeaveType() %></td>
                    <td><span class="status <%= statusClass %>"><%= status %></span></td>
                    <td><%= l.getPaidExemptDays() %></td>
                </tr>
                <%   }
                   } else { %>
                <tr>
                    <td colspan="5" style="color:#888;">No leave records found for this period.</td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <div style="text-align:center; margin-top:20px;">
            <a href="adminDashboard.jsp" class="button-back">← Back to Dashboard</a>
        </div>
    </div>
</body>
</html>

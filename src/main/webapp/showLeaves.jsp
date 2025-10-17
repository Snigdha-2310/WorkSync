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

    <!-- ✅ Added CSS only -->
    <style>
        body {
            background: linear-gradient(to right, #e3f2fd, #f1f8e9); /* soft blue-green gradient */
            font-family: Arial, sans-serif;
            margin: 40px;
        }
        .container {
            background: #ffffff;
            padding: 25px 35px;
            border-radius: 15px;
            max-width: 800px;
            margin: auto;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
        }
        h2 {
            text-align: center;
            color: #1a237e;
            margin-bottom: 25px;
        }
        .card {
            background-color: #f9f9f9;
            border: 1px solid #ddd;
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 20px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        .card p {
            font-size: 15px;
            margin: 8px 0;
            color: #333;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: #ffffff;
            margin-top: 20px;
            border-radius: 10px;
            overflow: hidden;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
        }
        th, td {
            padding: 10px 12px;
            text-align: center;
            border: 1px solid #ddd;
        }
        th {
            background-color: #bbdefb;
            color: #0d47a1;
        }
        tr:nth-child(even) {
            background-color: #f7fbff;
        }
        .status.approved {
            color: #2e7d32;
            font-weight: bold;
        }
        .status.rejected {
            color: #c62828;
            font-weight: bold;
        }
        .status.pending {
            color: #ef6c00;
            font-weight: bold;
        }
        .button-back {
            background-color: #1976d2;
            color: white;
            text-decoration: none;
            padding: 8px 18px;
            border-radius: 6px;
            font-weight: bold;
        }
        .button-back:hover {
            background-color: #0d47a1;
        }
    </style>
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

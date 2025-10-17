<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String empId = (String) request.getAttribute("empId");
    java.util.List<com.src.model.Leave> leaves =
        (java.util.List<com.src.model.Leave>) request.getAttribute("leaves");
    Integer leavesTaken = (Integer) request.getAttribute("leavesTaken");
    Integer monthlyLeaves = (Integer) request.getAttribute("monthlyLeaves");
    Integer salaryFinal = (Integer) request.getAttribute("salaryFinal");
    Integer baseSalary = (Integer) request.getAttribute("baseSalary");
    Integer deduction = (Integer) request.getAttribute("deduction");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Employee Leaves - <%= empId %></title>
    <link rel="stylesheet" href="css/style.css">

    <!-- ✅ Added only background and minor visual styling -->
    <style>
        body {
            background: linear-gradient(to right, #e0f7fa, #f1f8e9); /* soft teal-green gradient */
            font-family: Arial, sans-serif;
            margin: 30px;
        }
        h3, h4 {
            color: #2c3e50;
        }
        table {
            border-collapse: collapse;
            width: 80%;
            margin-top: 15px;
            margin-bottom: 20px;
            background-color: #ffffff;
            box-shadow: 0 3px 10px rgba(0, 0, 0, 0.1);
        }
        th, td {
            padding: 10px;
            border: 1px solid #ddd;
        }
        th {
            background-color: #e3f2fd;
        }
        form {
            background-color: #ffffff;
            padding: 15px;
            border-radius: 10px;
            box-shadow: 0 3px 10px rgba(0, 0, 0, 0.1);
            width: fit-content;
        }
        button {
            background-color: #1976d2;
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 5px;
            cursor: pointer;
        }
        button:hover {
            background-color: #0d47a1;
        }
        a {
            text-decoration: none;
            color: #1565c0;
            font-weight: bold;
        }
        a:hover {
            color: #0d47a1;
        }
    </style>
</head>
<body>
    <h3>Employee: <%= empId %></h3>
    <p>Working days till now: <!-- admin can compute if needed --> </p>
    <p>Leaves taken this month: <%= leavesTaken %></p>
    <p>Leaves left:
        <%= (monthlyLeaves - leavesTaken) < 0 ? 0 : (monthlyLeaves - leavesTaken) %>
    </p>
    <p>
        Salary calculation:
        <%= baseSalary %> - <%= deduction %> * <%= leavesTaken %> = <%= salaryFinal %>
    </p>

    <h4>Leaves (most recent first)</h4>
    <table border="1">
        <tr>
            <th>Start</th>
            <th>End</th>
            <th>Status</th>
            <th>Approved By</th>
        </tr>
        <% for (com.src.model.Leave l : leaves) { %>
            <tr>
                <td><%= l.getStartDate() %></td>
                <td><%= l.getEndDate() %></td>
                <td><%= l.getStatus() %></td>
                <td><%= l.getApprovedBy() == null ? "-" : l.getApprovedBy() %></td>
            </tr>
        <% } %>
    </table>

    <h4>Edit monthly leaves for this user</h4>
    <form action="showLeaves" method="post">
        <input type="hidden" name="empId" value="<%= empId %>">
        <label>Monthly Leaves:</label>
        <input type="number" name="monthlyLeaves" value="<%= monthlyLeaves %>" min="0">
        <button type="submit">Update</button>
    </form>

    <p><a href="adminDashboard.jsp">Back to Admin Dashboard</a></p>
</body>
</html>

<%@ page contentType="text/html;charset=UTF-8" language="java" session="true" %>
<%@ page import="com.src.dao.LeaveDaoImpl, com.src.model.User, java.util.List" %>
<%@ page import="java.time.Year, java.time.LocalDate, java.util.Map, java.util.HashMap, java.util.Locale, java.util.Collections, java.util.Comparator, java.time.Month" %>
<%
  User admin = (User) session.getAttribute("user");
  if (admin == null) { response.sendRedirect("index.jsp"); return; }
  LeaveDaoImpl dao = new LeaveDaoImpl();
  List<com.src.model.Leave> pending = dao.getPendingLeaves();
  List<User> employees = dao.getAllEmployees();
  
  int holidayYear = LocalDate.now().getYear();
  int holidayMonth = LocalDate.now().getMonthValue();
  
  String yearParam = request.getParameter("holidayYear");
  String monthParam = request.getParameter("holidayMonth");
  
  if (yearParam != null && monthParam != null) {
      try {
          holidayYear = Integer.parseInt(yearParam);
          holidayMonth = Integer.parseInt(monthParam);
      } catch (NumberFormatException e) {
      }
  }

  List<java.time.LocalDate> holidays = dao.getHolidaysForMonth(holidayYear, holidayMonth);
  Map<java.time.LocalDate, String> holidayDetails = new HashMap<>();
  
  try (java.sql.Connection con = com.src.dao.DBUtil.getConnection();
       java.sql.PreparedStatement ps = con.prepareStatement("SELECT holiday_date, description FROM holidays WHERE EXTRACT(YEAR FROM holiday_date)=? AND EXTRACT(MONTH FROM holiday_date)=? ORDER BY holiday_date ASC")) {
    ps.setInt(1, holidayYear);
    ps.setInt(2, holidayMonth);
    java.sql.ResultSet rs = ps.executeQuery();
    while (rs.next()) {
      holidayDetails.put(rs.getDate("holiday_date").toLocalDate(), rs.getString("description"));
    }
  } catch(Exception e){ e.printStackTrace(); }

  Collections.sort(holidays, Comparator.naturalOrder());
  
  String activeTab = (String) session.getAttribute("activeTab");
  String requestedTab = request.getParameter("activeTab");
  if (requestedTab != null && !requestedTab.isEmpty()) {
      activeTab = requestedTab;
  }
  if (activeTab == null || activeTab.isEmpty()) {
      activeTab = "pendingLeaves";
  }
%>
<!DOCTYPE html>
<html>
<head>
  <title>Admin Dashboard</title>
  <link rel="stylesheet" href="css/style.css">

  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
  <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
  
  <script src="js/app.js"></script>
  <style>
    /* ✅ Added only background color */
    body {
      background: linear-gradient(to right, #f0f7ff, #e8f5e9); /* soft blue-green gradient */
      font-family: Arial, sans-serif;
      margin: 20px;
    }
    table { border-collapse: collapse; width: 100%; }
    td, th { padding: 8px; border: 1px solid #ccc; text-align: left; }
    th { background-color: #f2f2f2; }
    
    .navbar { list-style-type: none;
      margin: 0; padding: 0; overflow: hidden; background-color: #333; }
    .navbar li { float: left; }
    .navbar li a { display: block; color: white; text-align: center; padding: 14px 16px; text-decoration: none;
      cursor: pointer; }
    .navbar li a:hover { background-color: #111; }
    .content-section { display: none;
      margin-top: 20px; padding: 10px; border: 1px solid #eee; }
    .content-section.active { display: block; }

    .actions-group { display: flex; flex-direction: column;
      gap: 5px; }
    .action-row { display: flex; align-items: center; gap: 5px; }
    
    #holidayDateInput { cursor: pointer; } 
    
    .notification {
        padding: 10px;
        margin-bottom: 20px;
        background-color: #d4edda;
        color: #155724;
        border: 1px solid #c3e6cb;
        border-radius: 5px;
        display: block;
        font-weight: bold;
    }
  </style>
  <script>
    function showSection(sectionId, element) {
      document.querySelectorAll('.content-section').forEach(section => {
        section.classList.remove('active');
      });
      document.getElementById(sectionId).classList.add('active');
      document.querySelectorAll('.navbar li a').forEach(link => {
        link.style.backgroundColor = '';
      });
      element.style.backgroundColor = '#111';
      document.getElementById('activeTabHidden').value = sectionId;
    }

    function setTabAndSubmit(form, tabId) {
        const hiddenInput = form.querySelector('input[name="activeTab"]');
        if (hiddenInput) {
            hiddenInput.value = tabId;
        }
        form.submit();
    }
    
    window.onload = function() {
      <% 
        String msg = (String) session.getAttribute("message");
        String err = (String) session.getAttribute("error");
        String currentActiveTab = activeTab;
        if (msg != null) {
      %>
        showToast("<%= msg.replace("\"","\\\"") %>");
      <%
          session.removeAttribute("message");
        }
        if (err != null) {
      %>
        showToast("<%= err.replace("\"","\\\"") %>");
      <%
          session.removeAttribute("error");
        }
        session.removeAttribute("activeTab");
      %>
      
      const defaultLink = document.querySelector('.navbar li a[onclick*=\'' + '<%= activeTab %>' + '\']');
      if (defaultLink) {
        showSection('<%= activeTab %>', defaultLink);
      } else {
          const firstLink = document.querySelector('.navbar li a');
          if (firstLink) {
              showSection('pendingLeaves', firstLink);
          }
      }
      initHolidayPicker();
    };

    function initHolidayPicker() {
      const currentYear = new Date().getFullYear();
      fetch('/WorkSync3/api/holidays/all')
        .then(response => {
            if (!response.ok) {
                return fetch('/WorkSync3/api/holidays?year=' + currentYear + '&month=' + (new Date().getMonth() + 1))
                       .then(r => r.json());
            }
            return response.json();
        })
        .then(holidays => {
            const holDates = holidays.map(s => s.toString());
            flatpickr("#holidayDateInput", {
                dateFormat: "Y-m-d",
                placeholder: "yyyy-mm-dd",
                minDate: "today",
                disable: [
                    date => (date.getDay() === 0 || date.getDay() === 6),
                    function(date) {
                        const dateString = date.toISOString().split('T')[0];
                        return holDates.includes(dateString);
                    }
                ],
            });
        })
        .catch(e => {
            console.error("Error fetching holidays:", e);
            flatpickr("#holidayDateInput", {
                dateFormat: "Y-m-d",
                placeholder: "yyyy-mm-dd",
                minDate: "today",
                disable: [date => (date.getDay() === 0 || date.getDay() === 6)],
            });
        });
    }
  </script>
</head>
<body>
  <h2>Admin Dashboard - Welcome Admin!</h2>
  
  <ul class="navbar">
    <li><a id="pendingLeavesLink" onclick="showSection('pendingLeaves', this)">Pending Leaves</a></li>
    <li><a id="employeesLink" onclick="showSection('employees', this)">Employees</a></li>
    <li><a id="setHolidaysLink" onclick="showSection('setHolidays', this)">Set Holidays</a></li>
    <li><a id="existingHolidaysLink" onclick="showSection('existingHolidays', this)">Existing Holidays</a></li>
    <li style="float:right"><a href="logout">Logout</a></li>
  </ul>
  
  <input type="hidden" id="activeTabHidden" value="<%= activeTab %>"/>

  <div id="pendingLeaves" class="content-section active">
    <h3>Pending Leaves</h3>
    <table>
      <tr><th>ID</th><th>Emp</th><th>Type</th><th>Start</th><th>End</th><th>Reason</th><th>Action</th></tr>
      <%
        for (com.src.model.Leave l : pending) {
      %>
        <tr>
          <td><%= l.getId() %></td>
          <td><%= l.getEmpId() %></td>
          <td><%= l.getLeaveType() %></td>
          <td><%= l.getStartDate() %></td>
          <td><%= l.getEndDate() %></td>
          <td><%= l.getReason() %></td>
          <td>
            <form style="display:inline" action="ApproveLeaveServlet" method="post" 
                  onsubmit="setTabAndSubmit(this, 'pendingLeaves'); return false;">
              <input type="hidden" name="leaveId" value="<%= l.getId() %>"/>
              <input type="hidden" name="activeTab" value="pendingLeaves"/>
              <button name="action" value="approve">Approve</button>
            </form>
            <form style="display:inline" action="RejectLeaveServlet" method="post"
                  onsubmit="setTabAndSubmit(this, 'pendingLeaves'); return false;">
              <input type="hidden" name="leaveId" value="<%= l.getId() %>"/>
              <input type="hidden" name="activeTab" value="pendingLeaves"/>
              <button name="action" value="reject" class="reject-btn">Reject</button>
            </form>
          </td>
        </tr>
      <% } %>
    </table>
  </div>

  <div id="employees" class="content-section">
    <h3>Employees</h3>
    <table>
      <tr>
        <th>EmpID</th>
        <th>Name</th>
        <th>Paid Leaves/month</th>
        <th>Deduction/day</th>
        <th>Actions</th>
      </tr>
      <%
        for (User u : employees) {
      %>
      <tr>
        <td><%= u.getEmpId() %></td>
        <td><%= u.getName() %></td>
        <td><%= u.getMonthlyLeaves() %></td>
        <td><%= u.getDeductionPerLeave() %></td>
        <td>
          <div class="actions-group">
            <form action="updateUserSettings" method="post" style="display:inline" class="action-row" 
                  onsubmit="setTabAndSubmit(this, 'employees'); return false;">
              <input type="hidden" name="empId" value="<%= u.getEmpId()%>"/>
              <input type="hidden" name="employeeName" value="<%= u.getName()%>"/> 
              <input type="hidden" name="activeTab" value="employees"/>
              <label>Change Paid Leaves/month: <input name="monthlyLeaves" size="3" value="<%= u.getMonthlyLeaves()%>"/></label>
              <label>Change Deduction/day: <input name="deductionPerLeave" size="4" value="<%= u.getDeductionPerLeave()%>"/></label>
              <button type="submit">Update</button>
            </form>
            
            <form action="showEmployeeLeaves" method="get" style="display:inline" class="action-row">
              <input type="hidden" name="empId" value="<%= u.getEmpId()%>"/>
              <label>Year: 
                <select name="year">
                  <% for (int y=Year.now().getValue(); y>=Year.now().getValue()-5; y--) { %>
                    <option value="<%= y %>" <%= (y == Year.now().getValue()) ? "selected" : "" %>><%= y %></option>
                  <% } %>
                </select>
              </label>
              <label>Month: 
                <select name="month">
                  <% 
                    int currentMonth = LocalDate.now().getMonthValue();
                    for (int m=1; m<=12; m++) { 
                      String monthName = Month.of(m).getDisplayName(java.time.format.TextStyle.SHORT, Locale.ENGLISH);
                  %>
                    <option value="<%= m %>" <%= (m == currentMonth) ? "selected" : "" %>><%= monthName %></option>
                  <% } %>
                </select>
              </label>
              <button type="submit">Show Leaves</button>
            </form>
          </div>
        </td>
      </tr>
      <% } %>
    </table>
  </div>

  <div id="setHolidays" class="content-section">
    <h3>Set Holidays</h3>
    <form action="addHoliday" method="post" onsubmit="setTabAndSubmit(this, 'setHolidays'); return false;">
      <input type="hidden" name="activeTab" value="setHolidays"/>
      <label>Select Holiday Date: 
        <input type="text" id="holidayDateInput" name="holidayDate" required placeholder="yyyy-mm-dd">
      </label>
      <label>Description:
        <input type="text" name="description" placeholder="e.g., Diwali" required>
      </label>
      <button type="submit">Add Holiday</button>
    </form>
  </div>
  
  <div id="existingHolidays" class="content-section">
    <h4>Existing Holidays:</h4>
    
    <form action="adminDashboard.jsp" method="get" style="margin-bottom: 15px;">
        <label>Select Month/Year:
            <select name="holidayYear">
                <% for (int y=Year.now().getValue(); y<=Year.now().getValue()+5; y++) { %>
                    <option value="<%= y %>" <%= (y == holidayYear) ? "selected" : "" %>><%= y %></option>
                <% } %>
            </select>
            <select name="holidayMonth">
                <% 
                  for (int m=1; m<=12; m++) { 
                    String monthName = Month.of(m).getDisplayName(java.time.format.TextStyle.FULL, Locale.ENGLISH);
                %>
                    <option value="<%= m %>" <%= (m == holidayMonth) ? "selected" : "" %>><%= monthName %></option>
                <% } %>
                </select>
        </label>
        <input type="hidden" name="activeTab" value="existingHolidays"/> 
        <button type="submit">View Holidays</button>
    </form>
    
    <h5>Holidays in <%= Month.of(holidayMonth).getDisplayName(java.time.format.TextStyle.FULL, Locale.ENGLISH) %> <%= holidayYear %>:</h5>

    <table border="1" cellpadding="6">
      <tr><th>Date</th><th>Description</th></tr>
      <%
        for (java.time.LocalDate h : holidays) {
      %>
        <tr>
          <td><%= h %></td>
          <td><%= holidayDetails.get(h) %></td>
        </tr>
      <% } %>
    </table>
  </div>
  
</body>
</html>

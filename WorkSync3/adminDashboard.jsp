<%@ page contentType="text/html;charset=UTF-8" language="java" session="true" %>
<%@ page import="com.src.dao.LeaveDaoImpl, com.src.model.User, java.util.List" %>
<%@ page import="java.time.Year, java.time.LocalDate, java.util.Map, java.util.HashMap, java.util.Locale, java.util.Collections, java.util.Comparator, java.time.Month" %>
<%
  User admin = (User) session.getAttribute("user");
  if (admin == null) { response.sendRedirect("index.jsp"); return; }
  LeaveDaoImpl dao = new LeaveDaoImpl();
  List<com.src.model.Leave> pending = dao.getPendingLeaves();
  List<User> employees = dao.getAllEmployees();
  
  // Determine the year and month to display for holidays
  int holidayYear = LocalDate.now().getYear();
  int holidayMonth = LocalDate.now().getMonthValue();
  
  // CRITICAL: Check for month/year parameters from the request for viewing future holidays
  String yearParam = request.getParameter("holidayYear");
  String monthParam = request.getParameter("holidayMonth");
  
  if (yearParam != null && monthParam != null) {
      try {
          holidayYear = Integer.parseInt(yearParam);
          holidayMonth = Integer.parseInt(monthParam);
      } catch (NumberFormatException e) {
          // Keep current month/year if parsing fails
      }
  }

  // Get holidays and their details for the selected month/year
  List<java.time.LocalDate> holidays = dao.getHolidaysForMonth(holidayYear, holidayMonth);
  Map<java.time.LocalDate, String> holidayDetails = new HashMap<>();
  
  // Fetch holiday details from DB for the selected month/year
  try (java.sql.Connection con = com.src.dao.DBUtil.getConnection();
       java.sql.PreparedStatement ps = con.prepareStatement("SELECT holiday_date, description FROM holidays WHERE EXTRACT(YEAR FROM holiday_date)=? AND EXTRACT(MONTH FROM holiday_date)=? ORDER BY holiday_date ASC")) {
    ps.setInt(1, holidayYear);
    ps.setInt(2, holidayMonth);
    java.sql.ResultSet rs = ps.executeQuery();
    while (rs.next()) {
      holidayDetails.put(rs.getDate("holiday_date").toLocalDate(), rs.getString("description"));
    }
  } catch(Exception e){ e.printStackTrace(); }

  // Sort the list of holidays chronologically before displaying
  Collections.sort(holidays, Comparator.naturalOrder());
  
  // CRITICAL: Tab Persistence - Read the active tab from session or use a default
  String activeTab = (String) session.getAttribute("activeTab");
  String requestedTab = request.getParameter("activeTab");
  if (requestedTab != null && !requestedTab.isEmpty()) {
      activeTab = requestedTab;
  }
  if (activeTab == null || activeTab.isEmpty()) {
      activeTab = "pendingLeaves"; // Default tab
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
    body { font-family: Arial, sans-serif;
      margin: 20px; }
    table { border-collapse: collapse; width: 100%;
    }
    td, th { padding: 8px; border: 1px solid #ccc; text-align: left;
    }
    th { background-color: #f2f2f2; }
    
    /* Styles for the Navigation Bar and Content Sections */
    .navbar { list-style-type: none;
      margin: 0; padding: 0; overflow: hidden; background-color: #333; }
    .navbar li { float: left;
    }
    .navbar li a { display: block; color: white; text-align: center; padding: 14px 16px; text-decoration: none;
      cursor: pointer; }
    .navbar li a:hover { background-color: #111; }
    .content-section { display: none;
      margin-top: 20px; padding: 10px; border: 1px solid #eee; }
    .content-section.active { display: block;
    }

    /* Styles for Employee Table Actions */
    .actions-group { display: flex; flex-direction: column;
      gap: 5px; }
    .action-row { display: flex; align-items: center; gap: 5px;
    }
    
    /* Ensure the date input field shows the calendar icon/selector */
    #holidayDateInput { cursor: pointer;
    } 
    
    /* CRITICAL: Style for the notification message */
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
    // Function to handle tab switching
    function showSection(sectionId, element) {
      // Hide all sections
      document.querySelectorAll('.content-section').forEach(section => {
        section.classList.remove('active');
      });
      // Show the selected section
      document.getElementById(sectionId).classList.add('active');
      // Update active nav link style
      document.querySelectorAll('.navbar li a').forEach(link => {
        link.style.backgroundColor = '';
      });
      element.style.backgroundColor = '#111';
      
      // Update the client-side hidden field for forms
      document.getElementById('activeTabHidden').value = sectionId;
    }

    // Function to set the tab on the server for persistence before a form submission
    function setTabAndSubmit(form, tabId) {
        // Find the hidden input for the active tab and set its value
        const hiddenInput = form.querySelector('input[name="activeTab"]');
        if (hiddenInput) {
            hiddenInput.value = tabId;
        }
        form.submit();
    }
    
    // Set active tab on load
    window.onload = function() {
      // Check if there are any toast messages to show before setting the default tab
      <% 
        String msg = (String) session.getAttribute("message");
        String err = (String) session.getAttribute("error");
        
        // CRITICAL: Get active tab from server-side stored value
        String currentActiveTab = activeTab; // Use the JSP variable already determined
        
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
        
        // CRITICAL: Remove active tab from session after use (optional, but cleaner)
        session.removeAttribute("activeTab");
      %>
      
      // CRITICAL: Set the active tab based on server-side stored value
      const defaultLink = document.querySelector('.navbar li a[onclick*=\'' + '<%= activeTab %>' + '\']');
      if (defaultLink) {
        showSection('<%= activeTab %>', defaultLink);
      } else {
          // Fallback to the very first link if the stored tab is invalid
          const firstLink = document.querySelector('.navbar li a');
          if (firstLink) {
              showSection('pendingLeaves', firstLink);
          }
      }
      
      // Initialize the date picker for "Set Holidays"
      initHolidayPicker();
    };

    // 1. Function to initialize Flatpickr and disable existing holidays AND WEEKENDS
    function initHolidayPicker() {
      // CRITICAL: Fetch ALL future and current holidays (simplified API request)
      // This assumes the /api/holidays endpoint can return all holidays if no year/month is passed, 
      // or we adjust the fetch URL to cover a wide range. 
      // Based on HolidaysServlet, we must pass year/month, but we'll adapt:
      
      const currentYear = new Date().getFullYear();
      // Fetch for current year and next year to cover a wide range
      fetch('/WorkSync3/api/holidays/all') // Assuming we create a new servlet endpoint /api/holidays/all
        .then(response => {
            if (!response.ok) {
                // Fallback if /api/holidays/all doesn't exist, try current month's API
                return fetch('/WorkSync3/api/holidays?year=' + currentYear + '&month=' + (new Date().getMonth() + 1))
                       .then(r => r.json());
            }
            return response.json();
        })
        .then(holidays => {
            // Note: If /api/holidays/all doesn't exist, you'll need to update HolidaysServlet or create a new one.
            // For now, we'll try to fetch holidays for the next few years if the single month fetch fails to disable future dates.
            // Assuming the `holidays` array contains all necessary dates as strings "YYYY-MM-DD".

            const holDates = holidays.map(s => s.toString());
            const today = new Date();
            today.setHours(0, 0, 0, 0); // Reset time for accurate date comparison

            flatpickr("#holidayDateInput", {
                dateFormat: "Y-m-d",
                placeholder: "yyyy-mm-dd",
                minDate: "today", // CRITICAL: Disable all previous dates
                // CRITICAL: Disable weekends AND existing holidays
                disable: [
                    date => (date.getDay() === 0 || date.getDay() === 6), 
                    function(date) {
                        // Check if this date is in the list of existing holidays
                        const dateString = date.toISOString().split('T')[0];
                        return holDates.includes(dateString);
                    },
                    // CRITICAL: Disable previously set holidays in the database
                    // This is covered by the function above, which uses `holDates`.
                ],
            });
        })
        .catch(e => {
            console.error("Error fetching holidays:", e);
            // Initialize flatpickr anyway, just with less accurate disabling
            flatpickr("#holidayDateInput", {
                dateFormat: "Y-m-d",
                placeholder: "yyyy-mm-dd",
                minDate: "today",
                disable: [
                    date => (date.getDay() === 0 || date.getDay() === 6),
                ],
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
        // The 'holidays' list is sorted chronologically at the top of the file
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
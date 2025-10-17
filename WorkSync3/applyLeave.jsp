<%@ page contentType="text/html;charset=UTF-8" language="java" session="true" %>
<%@ page import="com.src.model.User" %>
<%
  User user = (User) session.getAttribute("user");
  if (user == null) { 
      response.sendRedirect("index.jsp"); 
      return; 
  }
%>
<!DOCTYPE html>
<html>
<head>
  <title>Apply Leave</title>
  <link rel="stylesheet" href="css/style.css">

  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
  <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
  <script src="js/app.js"></script>

  <style>
    body {
      font-family: Arial, sans-serif;
      margin: 20px;
    }
    h2 {
      text-align: center;
      color: #2c3e50;
    }
    form {
      background: #fff;
      max-width: 500px;
      margin: 30px auto;
      padding: 25px;
      border-radius: 15px;
      box-shadow: 0 4px 10px rgba(0,0,0,0.1);
    }
    label {
      font-weight: bold;
      display: block;
      margin-top: 10px;
    }
    input, select, textarea {
      width: 100%;
      margin-top: 5px;
      padding: 10px;
      border-radius: 8px;
      border: 1px solid #ccc;
      font-size: 14px;
    }
    textarea {
      resize: vertical;
    }
    button {
      margin-top: 15px;
      background-color: #2980b9;
      color: white;
      border: none;
      padding: 10px 20px;
      border-radius: 8px;
      cursor: pointer;
      font-weight: bold;
      width: 100%;
      transition: background-color 0.3s ease;
    }
    button:hover {
      background-color: #1c5985;
    }
    a {
      display: inline-block;
      margin-top: 15px;
      text-align: center;
      text-decoration: none;
      color: #2980b9;
      font-weight: bold;
    }
    a:hover {
      color: #1c5985;
    }
  </style>
</head>
<body>
  <h2>Apply Leave</h2>

  <form action="ApplyLeaveServlet" method="post" id="applyForm">
    <label>Type:</label>
    <select id="leaveType" name="leaveType" required>
      <option value="CASUAL">Casual Leave</option>
      <option value="SICK">Sick Leave</option>
      <option value="PATERNITY">Paternity Leave</option>
      <option value="MATERNITY">Maternity Leave</option>
      <option value="MARRIAGE">Marriage Leave</option>
      <option value="BEREAVEMENT">Bereavement Leave</option>
      <option value="LOSS_OF_PAY">Loss of Pay (LoP)</option>
    </select>

    <label>Start Date:</label>
    <input id="startDate" name="startDate" required />

    <label>End Date:</label>
    <input id="endDate" name="endDate" required />

    <label>Reason:</label>
    <textarea name="reason" id="reason" rows="4" cols="50" placeholder="Enter reason for leave..." required></textarea>

    <button type="submit">Apply</button>
    <a href="employeeDashboard.jsp">← Back to Dashboard</a>
  </form>

  <script>
    let globalHolidayDates = [];

    async function fetchAllHolidays() {
        const currentYear = new Date().getFullYear();
        let allHolidays = [];

        const fetchYear = async (year) => {
            try {
                // ⭐ PATH CORRECTION: Using the correct /WorkSync3 context root
                let response = await fetch('/WorkSync3/api/holidays?year=' + year);
                
                if (response.ok) {
                    return await response.json(); 
                } else {
                    console.error(`Failed to fetch holidays for ${year}. Status: ${response.status}`);
                    return [];
                }
            } catch (error) {
                // This catches the SyntaxError caused by the 404 returning HTML
                console.error("Error processing holiday data. CHECK SERVLET MAPPING FOR /api/holidays:", error);
                return [];
            }
        };

        allHolidays = allHolidays.concat(await fetchYear(currentYear));
        allHolidays = allHolidays.concat(await fetchYear(currentYear + 1));

        globalHolidayDates = allHolidays.map(s => new Date(s).toISOString().split('T')[0]);
        console.log("Fetched Holidays (Dates to disable):", globalHolidayDates);
    }


    function initPickers() {
      const holDates = globalHolidayDates;
      
      flatpickr("#startDate", {
        dateFormat: "Y-m-d",
        minDate: "today", 
        disable: [
          date => (date.getDay() === 0 || date.getDay() === 6),
          ...holDates 
        ],
        onChange: [handleAutoEnd, updateEndDateMin]
      });
      
      flatpickr("#endDate", {
        dateFormat: "Y-m-d",
        disable: [
          date => (date.getDay() === 0 || date.getDay() === 6),
          ...holDates
        ]
      });
      
      updateEndDateMin(); 
    }
    
    function updateEndDateMin() {
        const fpStart = document.getElementById('startDate')._flatpickr;
        const fpEnd = document.getElementById('endDate')._flatpickr;
        
        if (fpStart && fpStart.selectedDates.length && fpEnd) {
            const start = fpStart.selectedDates[0];
            fpEnd.set('minDate', start);
            
            if (fpEnd.selectedDates.length && fpEnd.selectedDates[0] < start) {
                fpEnd.setDate(start, true);
            }
        } else if (fpEnd) {
            fpEnd.set('minDate', 'today');
        }
    }


    function handleAutoEnd() {
      var type = document.getElementById('leaveType').value;
      var fpStart = document.getElementById('startDate')._flatpickr;
      if (!fpStart || !fpStart.selectedDates.length) return;
      
      var start = fpStart.selectedDates[0];
      var end = new Date(start);
      
      if (type === 'MATERNITY') {
          end.setDate(end.getDate() + 180 - 1); 
          document.getElementById('endDate')._flatpickr.setDate(end, true);
      } else if (type === 'PATERNITY') {
          end.setDate(end.getDate() + 15 - 1); 
          document.getElementById('endDate')._flatpickr.setDate(end, true);
      }
    }

    document.getElementById('leaveType').addEventListener('change', handleAutoEnd);

    // Initial load
    fetchAllHolidays().then(initPickers);

    document.getElementById('applyForm').addEventListener('submit', function(e) {
      var s = document.getElementById('startDate').value;
      var en = document.getElementById('endDate').value;
      var reason = document.getElementById('reason').value.trim();

      if (!s || !en) { alert('Please select dates'); e.preventDefault(); return; }
      if (new Date(s) > new Date(en)) { alert('Start date must be before end date'); e.preventDefault(); return; }
      if (reason.length < 3) { alert('Please enter a valid reason'); e.preventDefault(); return; }
    });
  </script>
</body>
</html>
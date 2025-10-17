<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <title>Register | WorkSync</title>
  <link rel="stylesheet" href="css/style.css">
  <script src="js/app.js"></script>
</head>
<body>
  <div class="container">
    <h2>🧾 Employee Registration</h2>
    <form action="register" method="post" onsubmit="return validateRegistrationForm()">
      <label>Employee ID</label>
      <input type="text" id="empId" name="empId" placeholder="e.g. emp001" required>

      <label>Full Name</label>
      <input type="text" id="name" name="name" placeholder="Enter your full name" required>

      <label>Username</label>
      <input type="text" id="username" name="username" placeholder="e.g. emp001" required>

      <label>Password</label>
      <input type="password" id="password" name="password" placeholder="Min 8 chars, 1 uppercase, 1 special char" required>

      <label>Role</label>
      <select name="role" required>
        <option value="">Select Role</option>
        <option value="EMPLOYEE">Employee</option>
      </select>

      <label>Joining Date</label>
      <input type="date" name="joiningDate" required>

      <button type="submit">Register</button>
    </form>

    <p style="text-align:center; margin-top: 15px;">
      Already have an account? <a href="index.jsp">Login</a>
    </p>
  </div>
</body>
</html>

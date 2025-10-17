package com.src.mn;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.src.dao.LeaveDaoImpl;
import com.src.model.User;

@WebServlet("/register")
public class EmployeeRegistrationServlet extends HttpServlet {
    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String empId = req.getParameter("empId").trim();
        String username = req.getParameter("username").trim();
        String name = req.getParameter("name").trim();
        String password = req.getParameter("password");

        // server side validation
        if (!empId.matches("^emp\\d{3}$") || !username.equals(empId)) {
            req.getSession().setAttribute("error", "EmpId must be 'emp' + 3 digits and must match username.");
            resp.sendRedirect("register.jsp");
            return;
        }
        if (!password.matches("^(?=.*[A-Z])(?=.*\\d)(?=.*[^A-Za-z0-9]).{8,}$")) {
            req.getSession().setAttribute("error", "Password doesn't meet the policy.");
            resp.sendRedirect("register.jsp");
            return;
        }

        User u = new User();
        u.setEmpId(empId);
        u.setName(name);
        u.setUsername(username);
        u.setPassword(password); // use hashing in production
        u.setRole("EMPLOYEE");
        u.setMonthlyLeaves(5);

        boolean created = dao.createUser(u);
        if (created) {
            req.getSession().setAttribute("success", "Registration successful. Please login.");
            resp.sendRedirect("index.jsp");
        } else {
            req.getSession().setAttribute("error", "Registration failed. Username may already exist.");
            resp.sendRedirect("register.jsp");
        }
    }
}
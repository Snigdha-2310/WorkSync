package com.src.mn;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.src.dao.LeaveDaoImpl;
import com.src.model.User;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username").trim();
        String password = req.getParameter("password").trim();
        String selectedRole = req.getParameter("role"); // from radio button
        if (selectedRole != null) selectedRole = selectedRole.trim().toUpperCase();

        System.out.println("ðŸ”¹ Login attempt: " + username + " | Role selected: " + selectedRole);

        // Validate credentials + role
        User user = dao.validateUser(username, password, selectedRole);

        if (user == null) {
            // Either invalid credentials OR wrong role
            System.out.println("âŒ Invalid username/password/role for " + username);
            req.getSession().setAttribute("error", "Invalid credentials or role selected!");
            resp.sendRedirect("index.jsp");
            return;
        }

        // Now double-check role consistency between DB and UI selection
        if (!user.getRole().equalsIgnoreCase(selectedRole)) {
            System.out.println("âš ï¸ Role mismatch! Expected: " + user.getRole() + ", selected: " + selectedRole);
            req.getSession().setAttribute("error", "Invalid role selection for this user!");
            resp.sendRedirect("index.jsp");
            return;
        }

        // âœ… Successful login
        HttpSession session = req.getSession();
        session.setAttribute("user", user);
        session.setAttribute("welcomeMessage", "Login successful. Welcome " + user.getName());

        if ("ADMIN".equalsIgnoreCase(selectedRole)) {
            resp.sendRedirect("adminDashboard.jsp");
        } else {
            resp.sendRedirect("employeeDashboard.jsp");
        }
    }
}
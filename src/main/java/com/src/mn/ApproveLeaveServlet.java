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

@WebServlet("/ApproveLeaveServlet")
public class ApproveLeaveServlet extends HttpServlet {
    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect("index.jsp");
            return;
        }
        User admin = (User) session.getAttribute("user");
        String adminName = admin.getName();
        
        // CRITICAL: Get active tab for persistence
        String activeTab = req.getParameter("activeTab");

        long leaveId = Long.parseLong(req.getParameter("leaveId"));
        String action = req.getParameter("action"); // approve or reject
        String status = "REJECTED".equalsIgnoreCase(action) ? "REJECTED" : "APPROVED";

        boolean updated = dao.updateLeaveStatus(leaveId, status, adminName);
        if (updated) {
            session.setAttribute("message", "Leave " + status.toLowerCase() + " successfully.");
        } else {
            session.setAttribute("error", "Failed to update leave.");
        }
        
        // CRITICAL: Set active tab before redirect
        if (activeTab != null) {
            session.setAttribute("activeTab", activeTab);
        }
        
        resp.sendRedirect("adminDashboard.jsp");
    }
}
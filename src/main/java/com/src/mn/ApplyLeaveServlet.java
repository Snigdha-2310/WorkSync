package com.src.mn;

import java.io.IOException;
import java.time.LocalDate;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.src.dao.LeaveDaoImpl;
import com.src.model.Leave;
import com.src.model.User;

@WebServlet("/ApplyLeaveServlet")
public class ApplyLeaveServlet extends HttpServlet {
    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect("index.jsp");
            return;
        }

        User emp = (User) session.getAttribute("user");
        String leaveType = req.getParameter("leaveType");
        LocalDate start = LocalDate.parse(req.getParameter("startDate"));
        LocalDate end = LocalDate.parse(req.getParameter("endDate"));

        // REQUIRED CHANGE: Use the new method to get the overlapping leave details
        Leave overlapLeave = dao.getOverlappingLeave(emp.getEmpId(), start, end);
        
        if (overlapLeave != null) {
            // New Notification Logic
            String status = overlapLeave.getStatus().toUpperCase();
            String msg = "Leave application failed! You already have a **" + status + "** leave covering " + overlapLeave.getStartDate() + " to " + overlapLeave.getEndDate() + ".";
            
            session.setAttribute("leaveNotification", msg);
            resp.sendRedirect("employeeDashboard.jsp");
            return;
        }

        Leave leave = new Leave();
        leave.setEmpId(emp.getEmpId());
        leave.setLeaveType(leaveType);
        leave.setStartDate((start));
        leave.setEndDate((end));
        leave.setReason(req.getParameter("reason")); 
        leave.setStatus("PENDING");
        leave.setApprovedBy(null);

        boolean success = dao.applyLeave(leave);
        if (success) {
            session.setAttribute("leaveNotification", "Leave applied successfully! Status: PENDING.");
        } else {
            session.setAttribute("leaveNotification", "Failed to apply leave! Database error.");
        }

        resp.sendRedirect("employeeDashboard.jsp");
    }
}
package com.src.mn;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.src.dao.LeaveDaoImpl;

@WebServlet("/updateUserSettings")
public class UpdateUserSettingsServlet extends HttpServlet {

    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        String empId = req.getParameter("empId");
        String employeeName = req.getParameter("employeeName"); // CRITICAL: Get employee name
        String monthlyLeaves = req.getParameter("monthlyLeaves");
        String deduction = req.getParameter("deductionPerLeave");
        
        // CRITICAL: Get active tab for persistence
        String activeTab = req.getParameter("activeTab");
        
        boolean success = false;

        if (empId != null) {
            try {
                if (monthlyLeaves != null) {
                    dao.updateUserMonthlyLeaves(empId, Integer.parseInt(monthlyLeaves));
                    success = true;
                }

                if (deduction != null) {
                    // Update deduction_per_leave
                    java.sql.Connection con = com.src.dao.DBUtil.getConnection();
                    java.sql.PreparedStatement ps = con.prepareStatement(
                            "UPDATE users SET deduction_per_leave=? WHERE emp_id=?"
                    );
                    ps.setInt(1, Integer.parseInt(deduction));
                    ps.setString(2, empId);
                    if (ps.executeUpdate() > 0) {
                        success = true;
                    }
                    ps.close();
                    con.close();
                }
                
                if (success) {
                    // CRITICAL: Set success message with employee name
                    session.setAttribute("message", "Employee details updated for \"" + employeeName + "\"");
                } else {
                    session.setAttribute("error", "No changes were applied for " + employeeName + ".");
                }

            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("error", "Error updating employee details for " + employeeName + ": " + e.getMessage());
            }
        }
        
        // CRITICAL: Set active tab before redirect
        if (activeTab != null) {
            session.setAttribute("activeTab", activeTab);
        }

        resp.sendRedirect("adminDashboard.jsp");
    }
}
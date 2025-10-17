package com.src.mn;

import java.io.IOException;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.YearMonth;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.src.dao.LeaveDaoImpl;
import com.src.model.User;

@WebServlet("/viewDashboard")
public class ViewLeaveServlet extends HttpServlet {

    private LeaveDaoImpl dao = new LeaveDaoImpl();

    private int countWorkingDaysInMonthTillToday() {
        LocalDate today = LocalDate.now();
        YearMonth ym = YearMonth.of(today.getYear(), today.getMonth());
        LocalDate start = ym.atDay(1);
        int working = 0;

        for (LocalDate d = start; !d.isAfter(today); d = d.plusDays(1)) {
            DayOfWeek dow = d.getDayOfWeek();
            if (dow != DayOfWeek.SATURDAY && dow != DayOfWeek.SUNDAY) {
                working++;
            }
        }
        return working;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect("index.jsp");
            return;
        }

        User u = (User) session.getAttribute("user");
        String empId = u.getEmpId();

        int workingDays = countWorkingDaysInMonthTillToday();
        int leavesTaken = dao.countApprovedLeavesThisMonth(empId);
        int monthlyLeaves = dao.getMonthlyLeaves(empId);
        int leavesLeft = monthlyLeaves - leavesTaken;
        if (leavesLeft < 0) leavesLeft = 0;

        String baseSalaryStr = dao.getSetting("BASE_SALARY");
        String deductionStr = dao.getSetting("DEDUCTION_PER_LEAVE");
        int baseSalary = baseSalaryStr == null ? 60000 : Integer.parseInt(baseSalaryStr);
        int deduction = deductionStr == null ? 500 : Integer.parseInt(deductionStr);
        int salaryFinal = baseSalary - deduction * leavesTaken;

        // Get notification if any
        String notification = dao.getAndClearNotification(empId);
        if (notification != null)
            session.setAttribute("leaveNotification", notification);

        req.setAttribute("workingDays", workingDays);
        req.setAttribute("leavesTaken", leavesTaken);
        req.setAttribute("leavesLeft", leavesLeft);
        req.setAttribute("baseSalary", baseSalary);
        req.setAttribute("deduction", deduction);
        req.setAttribute("salaryFinal", salaryFinal);

        // Forward to employee dashboard
        req.getRequestDispatcher("employeeDashboard.jsp").forward(req, resp);
    }
}

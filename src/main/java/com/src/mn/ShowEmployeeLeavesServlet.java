package com.src.mn;

import java.io.IOException;
import java.time.YearMonth;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.src.dao.LeaveDaoImpl;
import com.src.model.Leave;

@WebServlet("/showEmployeeLeaves")
public class ShowEmployeeLeavesServlet extends HttpServlet {

    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Expected params: empId, year, month
        String empId = req.getParameter("empId");
        int year = Integer.parseInt(req.getParameter("year"));
        int month = Integer.parseInt(req.getParameter("month"));

        YearMonth ym = YearMonth.of(year, month);

        List<Leave> leaves = dao.getLeavesForEmployeeInMonth(empId, ym);
        int approvedDays = dao.countApprovedLeaveDaysInMonth(empId, ym);
        int paid = dao.getPaidLeavesPerMonth(empId);
        int exempt = dao.sumPaidExemptDaysInMonth(empId, ym);
        int baseSalary = dao.getUserBaseSalary(empId);
        int dedPer = dao.getUserDeduction(empId);

        int deductable = Math.max(0, approvedDays - paid - exempt);
        int deductionAmount = deductable * dedPer;
        int salaryFinal = baseSalary - deductionAmount;

        req.setAttribute("leaves", leaves);
        req.setAttribute("approvedDays", approvedDays);
        req.setAttribute("paidLeaves", paid);
        req.setAttribute("exemptDays", exempt);
        req.setAttribute("deductableDays", deductable);
        req.setAttribute("deductionAmount", deductionAmount);
        req.setAttribute("salaryFinal", salaryFinal);
        req.setAttribute("year", year);
        req.setAttribute("month", month);

        req.getRequestDispatcher("showLeaves.jsp").forward(req, resp);
    }
}

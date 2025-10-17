package com.src.mn;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Month;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.src.dao.DBUtil;

@WebServlet("/api/employee/leaves-summary")
public class EmployeeSummaryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String empId = req.getParameter("empId");
        String yearStr = req.getParameter("year");

        if (empId == null || yearStr == null) {
            resp.getWriter().write("{\"error\":\"Missing empId or year\"}");
            return;
        }

        int year = Integer.parseInt(yearStr);

        // Prepare result map
        Map<String, Object> result = new HashMap<>();
        List<String> months = new ArrayList<>();
        List<Integer> applied = new ArrayList<>();
        List<Integer> approved = new ArrayList<>();
        List<Integer> rejected = new ArrayList<>();

        // Fill for each month
        for (int m = 1; m <= 12; m++) {
            months.add(Month.of(m).name().substring(0, 3)); // JAN, FEB, ...
            applied.add(0);
            approved.add(0);
            rejected.add(0);
        }

        String sql = "SELECT EXTRACT(MONTH FROM applied_on) AS mon, status, COUNT(*) AS cnt "
                   + "FROM leaves WHERE emp_id = ? AND EXTRACT(YEAR FROM applied_on) = ? "
                   + "GROUP BY EXTRACT(MONTH FROM applied_on), status";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ps.setInt(2, year);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                int mon = rs.getInt("mon");
                String status = rs.getString("status");
                int count = rs.getInt("cnt");

                applied.set(mon - 1, applied.get(mon - 1) + count); // total leaves applied that month
                if ("APPROVED".equalsIgnoreCase(status))
                    approved.set(mon - 1, count);
                else if ("REJECTED".equalsIgnoreCase(status))
                    rejected.set(mon - 1, count);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        result.put("months", months);
        result.put("applied", applied);
        result.put("approved", approved);
        result.put("rejected", rejected);

        PrintWriter out = resp.getWriter();
      
        out.flush();
    }
}

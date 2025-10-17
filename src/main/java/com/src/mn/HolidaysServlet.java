package com.src.mn;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.src.dao.LeaveDaoImpl;

@WebServlet("/api/holidays")
public class HolidaysServlet extends HttpServlet {
    private LeaveDaoImpl dao = new LeaveDaoImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String yearStr = req.getParameter("year");
        String monthStr = req.getParameter("month");
        resp.setContentType("application/json");
        if (yearStr == null || monthStr == null) {
            resp.getWriter().print("[]");
            return;
        }
        int year = Integer.parseInt(yearStr);
        int month = Integer.parseInt(monthStr);
        List<LocalDate> holidays = dao.getHolidaysForMonth(year, month);
        String json = holidays.stream().map(LocalDate::toString).collect(Collectors.joining("\",\"", "[\"", "\"]"));
        resp.getWriter().print(json);
    }
}
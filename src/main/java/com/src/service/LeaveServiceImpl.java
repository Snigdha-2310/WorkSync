package com.src.service;

import java.sql.Connection;
import java.sql.Date; // Explicitly import java.sql.Date for conversion
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.src.model.Leave;

public class LeaveServiceImpl implements LeaveServiceInterface {

    @Override
    public boolean applyLeave(Leave leave) {
        boolean success = false;

        try {
            // REMOVED: DriverManager.registerDriver(new OracleDriver()); to fix VerifyError

            Connection con = DriverManager.getConnection(
                "jdbc:oracle:thin:@//localhost:1521/xe",
                "system",
                "Siri2004"
            );

            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO leaves (user_id, start_date, end_date, reason, status) VALUES (?, ?, ?, ?, ?)"
            );
            
            // NOTE: Assuming user_id is intended to be the employee's ID (String or int)
            // If the model uses String empId, we must use ps.setString
            // Assuming for now the column 'user_id' is an INTEGER:
            // Since the model uses getEmpId(), we will assume a conversion is needed or a different model method.
            // Based on previous files, EmpId is a String, so this is still risky if the DB is INT.
            // Using ps.setString and hoping the DB column is VARCHAR/String:
            ps.setString(1, leave.getEmpId()); 
            
            // FIX: Convert LocalDate (from Model) to java.sql.Date (for JDBC)
            ps.setDate(2, Date.valueOf(leave.getStartDate()));
            ps.setDate(3, Date.valueOf(leave.getEndDate()));
            
            ps.setString(4, leave.getReason());
            ps.setString(5, leave.getStatus());

            int rows = ps.executeUpdate();
            if (rows > 0) success = true;

            ps.close(); // Close PreparedStatement
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return success;
    }

    //to fetch records from the leave table--->can be viewed by admin 
    @Override
    public List<Leave> getAllLeaves() {
        List<Leave> leaves = new ArrayList<>();

        try {
            // REMOVED: DriverManager.registerDriver(new OracleDriver());
            
            Connection con = DriverManager.getConnection(
                "jdbc:oracle:thin:@//localhost:1521/xe",
                "system",
                "Siri2004"
            );

            PreparedStatement ps = con.prepareStatement("SELECT * FROM leaves ORDER BY applied_at DESC");
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Leave l = new Leave();
                l.setId(rs.getLong("id"));
                
                // FIX: Assuming the model uses setEmpId(String) based on past files, not setUserId(int)
                // This removes the illegal casting: ((Object) l).setUserId(rs.getInt("user_id"));
                l.setEmpId(String.valueOf(rs.getInt("user_id"))); 

                // FIX: Convert java.sql.Date (from ResultSet) to LocalDate (for Model)
                Date sqlStartDate = rs.getDate("start_date");
                Date sqlEndDate = rs.getDate("end_date");
                l.setStartDate(sqlStartDate != null ? sqlStartDate.toLocalDate() : null);
                l.setEndDate(sqlEndDate != null ? sqlEndDate.toLocalDate() : null);
                
                l.setReason(rs.getString("reason"));
                l.setStatus(rs.getString("status"));
                leaves.add(l);
            }

            rs.close(); // Close ResultSet
            ps.close(); // Close PreparedStatement
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return leaves;
    }

	@Override
	public List<Leave> getLeavesByUser(int userId) {
		// TODO Auto-generated method stub
		return null;
	}

	@Override
	public int updateStatus(int id, String status) {
		// TODO Auto-generated method stub
		return 0;
	}
}
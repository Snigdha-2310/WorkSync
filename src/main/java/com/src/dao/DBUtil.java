package com.src.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBUtil {
    // Update URL, USER, PASS for your environment
    private static final String URL = "jdbc:oracle:thin:@localhost:1521/xe"; // or XEPDB1 as needed
    private static final String USER = "system";
    private static final String PASS = "Siri2004";

    static {
        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
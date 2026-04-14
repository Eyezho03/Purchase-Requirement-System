package dao;

import java.sql.Connection;
import java.sql.SQLException;

public class TestDB {

    public static void main(String[] args) throws SQLException {

        System.out.println("Testing DB connection...");

        Connection conn = DBConnection.getConnection();

        if (conn != null) {
            System.out.println("SUCCESS: Connected to database!");
        } else {
            System.out.println("FAILED: Connection is NULL");
        }
    }
}
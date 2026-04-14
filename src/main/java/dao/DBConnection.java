package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBConnection — central JDBC connection factory for PRAS.
 *
 * Change DB_PASS to match your MySQL root password before running.
 */
public class DBConnection {

    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    private static final String URL =
        "jdbc:mysql://localhost:3306/pras_db"
      + "?useSSL=false"
      + "&serverTimezone=UTC"
      + "&allowPublicKeyRetrieval=true"
      + "&useUnicode=true"
      + "&characterEncoding=UTF-8";

    private static final String USER = "root";
    private static final String PASS = "5C@r1604";   // ← CHANGE to your MySQL password

    /**
     * Opens and returns a JDBC Connection.
     * Always call inside try-with-resources so it is closed automatically.
     */
    public static Connection getConnection() throws SQLException {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                "[PRAS] MySQL JDBC driver not found. " +
                "Add mysql-connector-j-8.x.jar to WEB-INF/lib.", e);
        }
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
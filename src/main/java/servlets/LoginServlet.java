package servlets;

import dao.UserDAO;
import model.StaffBean;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * LoginServlet — handles authentication for PRAS.
 *
 * GET  /login  → show login.jsp
 * POST /login  → validate credentials → create session → redirect to /dashboard
 *
 * Session attributes stored on success:
 *   "user"  → StaffBean (contains staffId, role, departmentId, departmentName)
 *
 * All other servlets read the role from:
 *   StaffBean user = (StaffBean) session.getAttribute("user");
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // If already logged in, skip login page
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email    = param(req, "email").toLowerCase();
        String password = param(req, "password");

        // ── Server-side validation ─────────────────────────────────────────
        if (email.isEmpty()) {
            req.setAttribute("errorMsg", "Email address is required.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }
        if (!email.endsWith("@gmail.com")) {
            req.setAttribute("errorMsg", "Only @gmail.com email addresses are accepted.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }
        if (password.isEmpty()) {
            req.setAttribute("errorMsg", "Password is required.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        // ── Authenticate against database ──────────────────────────────────
        UserDAO userDAO = new UserDAO();
        StaffBean user  = userDAO.authenticate(email, password);

        if (user != null) {
            // Destroy old session (session fixation prevention)
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();

            // Create fresh session
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);    // ← single source of truth
            session.setMaxInactiveInterval(30 * 60); // 30-minute timeout

            resp.sendRedirect(req.getContextPath() + "/dashboard");
        } else {
            req.setAttribute("errorMsg", "Incorrect email or password. Please try again.");
            req.setAttribute("lastEmail", email);
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v != null ? v.trim() : "";
    }
}
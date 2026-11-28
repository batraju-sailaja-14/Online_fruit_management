package com.fruitshop.servlet;

import com.fruitshop.dao.UserDAO;
import com.fruitshop.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet(name = "AuthServlet", urlPatterns = {"/auth", "/api/auth", "/AuthServlet"})
public class AuthServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");
        if (action == null) action = "check";

        HttpSession session = request.getSession(false);

        if ("logout".equalsIgnoreCase(action)) {
            if (session != null) {
                session.invalidate();
            }
            out.print("{\"success\":true,\"message\":\"Logged out successfully.\"}");
            return;
        }

        if ("verifyUser".equalsIgnoreCase(action)) {
            String identifier = request.getParameter("identifier");
            if (identifier == null || identifier.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Please enter a username or registered email.\"}");
                return;
            }
            User found = userDAO.getUserByUsernameOrEmail(identifier.trim());
            if (found == null) {
                out.print("{\"success\":false,\"message\":\"No registered customer account found for '" + escapeJson(identifier.trim()) + "'.\"}");
                return;
            }
            if (!found.isCustomer()) {
                out.print("{\"success\":false,\"message\":\"Password reset via this form is available for Customer accounts only.\"}");
                return;
            }
            out.print("{\"success\":true,\"found\":true,\"username\":\"" + escapeJson(found.getUsername()) + "\",\"fullName\":\"" + escapeJson(found.getFullName()) + "\",\"maskedEmail\":\"" + escapeJson(maskEmail(found.getEmail())) + "\",\"maskedPhone\":\"" + escapeJson(maskPhone(found.getPhone())) + "\"}");
            return;
        }

        // Default: check auth
        User user = session != null ? (User) session.getAttribute("user") : null;
        if (user != null) {
            out.print("{\"success\":true,\"loggedIn\":true,\"user\":" + user.toJson() + "}");
        } else {
            out.print("{\"success\":true,\"loggedIn\":false,\"user\":null}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");
        if (action == null) action = "login";

        HttpSession session = request.getSession(true);

        if ("login".equalsIgnoreCase(action)) {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String portal = request.getParameter("portal");

            if (username == null || password == null || username.trim().isEmpty() || password.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Username and password are required.\"}");
                return;
            }

            User user = userDAO.authenticate(username, password);
            if (user != null) {
                // If attempting to log into the Admin Portal without ADMIN or STAFF role
                if ("admin".equalsIgnoreCase(portal) && !user.isAdmin()) {
                    out.print("{\"success\":false,\"message\":\"Access Denied: This account does not have Administrator or Staff privileges. Please use the Customer Storefront.\"}");
                    return;
                }
                session.setAttribute("user", user);
                String redirectUrl = user.isAdmin() ? "admin.jsp" : "index.jsp";
                out.print("{\"success\":true,\"message\":\"Welcome back, " + user.getFullName() + "!\",\"role\":\"" + user.getRole() + "\",\"redirectUrl\":\"" + redirectUrl + "\",\"user\":" + user.toJson() + "}");
            } else {
                out.print("{\"success\":false,\"message\":\"Invalid username or password. Please check your credentials.\"}");
            }

        } else if ("register".equalsIgnoreCase(action)) {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String address = request.getParameter("address");

            if (username == null || password == null || fullName == null ||
                username.trim().isEmpty() || password.trim().isEmpty() || fullName.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Username, password, and full name are required.\"}");
                return;
            }

            if (userDAO.getUserByUsername(username.trim()) != null) {
                out.print("{\"success\":false,\"message\":\"Username '" + username + "' is already taken. Please choose another.\"}");
                return;
            }

            User newUser = new User(0, username.trim(), password.trim(), fullName.trim(),
                    email != null ? email.trim() : "",
                    phone != null ? phone.trim() : "",
                    address != null ? address.trim() : "",
                    "CUSTOMER");

            boolean registered = userDAO.register(newUser);
            if (registered) {
                User created = userDAO.getUserByUsername(username.trim());
                if (created != null) {
                    session.setAttribute("user", created);
                    out.print("{\"success\":true,\"message\":\"Account registered successfully! Welcome to Fresh Fruit Store.\",\"role\":\"CUSTOMER\",\"redirectUrl\":\"index.jsp\",\"user\":" + created.toJson() + "}");
                } else {
                    out.print("{\"success\":true,\"message\":\"Account registered successfully! Please log in.\",\"redirectUrl\":\"login.jsp\"}");
                }
            } else {
                out.print("{\"success\":false,\"message\":\"Registration failed. Please try again.\"}");
            }

        } else if ("quickLogin".equalsIgnoreCase(action)) {
            // Demo helper button for quick evaluation (Customer, Admin, Staff)
            String role = request.getParameter("role");
            String targetUser = "customer";
            String targetPass = "customer123";
            if ("admin".equalsIgnoreCase(role)) {
                targetUser = "admin";
                targetPass = "admin123";
            } else if ("staff".equalsIgnoreCase(role)) {
                targetUser = "staff";
                targetPass = "staff123";
            }

            User user = userDAO.authenticate(targetUser, targetPass);
            if (user != null) {
                session.setAttribute("user", user);
                String redirectUrl = user.isAdmin() ? "admin.jsp" : "index.jsp";
                out.print("{\"success\":true,\"message\":\"Quick logged in as " + user.getRole() + "!\",\"role\":\"" + user.getRole() + "\",\"redirectUrl\":\"" + redirectUrl + "\",\"user\":" + user.toJson() + "}");
            } else {
                out.print("{\"success\":false,\"message\":\"Demo user not found. Database initializing.\"}");
            }

        } else if ("forgotPassword".equalsIgnoreCase(action) || "resetPassword".equalsIgnoreCase(action)) {
            String identifier = request.getParameter("identifier");
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");
            String securityAnswer = request.getParameter("securityAnswer");

            if (identifier == null || identifier.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Please provide your username or registered email address.\"}");
                return;
            }
            if (newPassword == null || newPassword.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Please enter a new password.\"}");
                return;
            }
            if (newPassword.trim().length() < 4) {
                out.print("{\"success\":false,\"message\":\"Password must be at least 4 characters long.\"}");
                return;
            }
            if (confirmPassword != null && !confirmPassword.trim().isEmpty() && !newPassword.trim().equals(confirmPassword.trim())) {
                out.print("{\"success\":false,\"message\":\"New password and confirmation password do not match.\"}");
                return;
            }

            User user = userDAO.getUserByUsernameOrEmail(identifier.trim());
            if (user == null) {
                out.print("{\"success\":false,\"message\":\"No customer account found with username or email '" + escapeJson(identifier.trim()) + "'.\"}");
                return;
            }
            if (!user.isCustomer()) {
                out.print("{\"success\":false,\"message\":\"Self-service password reset is only permitted for Customer accounts.\"}");
                return;
            }

            // Optional security answer check: if provided, verify against email or phone
            if (securityAnswer != null && !securityAnswer.trim().isEmpty()) {
                String sec = securityAnswer.trim().toLowerCase();
                String email = user.getEmail() != null ? user.getEmail().toLowerCase() : "";
                String phone = user.getPhone() != null ? user.getPhone().replaceAll("[^0-9]", "") : "";
                String cleanSec = sec.replaceAll("[^0-9]", "");
                boolean matchEmail = email.contains(sec);
                boolean matchPhone = !cleanSec.isEmpty() && phone.contains(cleanSec);
                if (!matchEmail && !matchPhone) {
                    out.print("{\"success\":false,\"message\":\"Security verification failed. The provided verification details do not match the registered account.\"}");
                    return;
                }
            }

            boolean updated = userDAO.updatePassword(user.getId(), newPassword.trim());
            if (updated) {
                out.print("{\"success\":true,\"message\":\"Password for " + escapeJson(user.getFullName()) + " has been reset successfully! You can now sign in with your new password.\",\"username\":\"" + escapeJson(user.getUsername()) + "\"}");
            } else {
                out.print("{\"success\":false,\"message\":\"Could not update password. Please try again.\"}");
            }

        } else if ("verifyUser".equalsIgnoreCase(action)) {
            String identifier = request.getParameter("identifier");
            if (identifier == null || identifier.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Please enter your username or registered email.\"}");
                return;
            }
            User found = userDAO.getUserByUsernameOrEmail(identifier.trim());
            if (found == null) {
                out.print("{\"success\":false,\"message\":\"No customer account found for '" + escapeJson(identifier.trim()) + "'.\"}");
                return;
            }
            if (!found.isCustomer()) {
                out.print("{\"success\":false,\"message\":\"Password reset is only available for Customer accounts.\"}");
                return;
            }
            out.print("{\"success\":true,\"found\":true,\"username\":\"" + escapeJson(found.getUsername()) + "\",\"fullName\":\"" + escapeJson(found.getFullName()) + "\",\"maskedEmail\":\"" + escapeJson(maskEmail(found.getEmail())) + "\",\"maskedPhone\":\"" + escapeJson(maskPhone(found.getPhone())) + "\"}");

        } else {
            out.print("{\"success\":false,\"message\":\"Unknown action\"}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "");
    }

    private String maskEmail(String email) {
        if (email == null || !email.contains("@")) return "";
        String[] parts = email.split("@");
        String name = parts[0];
        if (name.length() <= 2) return name.charAt(0) + "*@" + parts[1];
        return name.charAt(0) + "***" + name.charAt(name.length() - 1) + "@" + parts[1];
    }

    private String maskPhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) return "";
        String clean = phone.replaceAll("\\s+", "");
        if (clean.length() <= 4) return "****";
        return clean.substring(0, Math.min(3, clean.length())) + " **** " + clean.substring(clean.length() - 4);
    }
}

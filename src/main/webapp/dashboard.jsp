<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.StaffBean" %>
<%
    StaffBean user = (StaffBean) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    String role = user.getRole();

    // Helper to safely read int attributes
    java.util.function.Function<String,Integer> intAttr = key -> {
        Object v = request.getAttribute(key);
        return (v instanceof Integer) ? (Integer) v : 0;
    };
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard — PRAS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background:#f1f5f9; font-family:'Segoe UI',sans-serif; }
        /* ── Layout ──────────────────────────────────────────────── */
        .pras-wrap { display:flex; min-height:100vh; }

        /* ── Sidebar ─────────────────────────────────────────────── */
        .sidebar {
            width:230px; min-width:230px; flex-shrink:0;
            background:linear-gradient(180deg,#0f172a 0%,#1e3a5f 100%);
            display:flex; flex-direction:column; padding:1.5rem 1rem;
        }
        .sb-brand { text-align:center; color:#fff; padding-bottom:1.4rem;
            border-bottom:1px solid rgba(255,255,255,.08); margin-bottom:1.4rem; }
        .sb-brand .logo { font-size:2rem; margin-bottom:.4rem; }
        .sb-brand .sys-name { font-size:.78rem; font-weight:700; letter-spacing:.6px; line-height:1.3; }
        .sb-brand .sys-abbr { font-size:1.1rem; font-weight:800; color:#60a5fa; }
        .sb-link {
            display:flex; align-items:center; gap:.65rem;
            color:#94a3b8; text-decoration:none; padding:.65rem .9rem;
            border-radius:8px; font-size:.86rem; margin-bottom:.15rem;
            transition:all .15s;
        }
        .sb-link:hover, .sb-link.active { background:rgba(255,255,255,.1); color:#fff; }
        .sb-link .ico { width:20px; text-align:center; font-size:.95rem; }
        .sb-spacer { flex:1; }
        .sb-user { padding:.75rem .9rem; border-top:1px solid rgba(255,255,255,.07);
            margin-top:.5rem; }
        .sb-user .name { color:#cbd5e1; font-size:.82rem; font-weight:600; }
        .sb-user .sub  { color:#64748b; font-size:.74rem; margin-top:.1rem; }
        .sb-logout { color:#f87171 !important; margin-top:.3rem; }
        .sb-logout:hover { background:rgba(248,113,113,.12) !important; }

        /* ── Main area ───────────────────────────────────────────── */
        .pras-main { flex:1; padding:2rem 2.5rem; overflow-y:auto; min-width:0; }

        /* ── Page header ─────────────────────────────────────────── */
        .page-hdr { margin-bottom:1.8rem; }
        .page-hdr h4 { font-size:1.3rem; font-weight:700; color:#0f172a; margin-bottom:.35rem; }
        .role-pill {
            display:inline-block; padding:.25rem .9rem; border-radius:20px;
            font-size:.72rem; font-weight:700; letter-spacing:.3px;
        }
        .role-STAFF  { background:#dbeafe; color:#1e40af; }
        .role-HOD    { background:#fef3c7; color:#92400e; }
        .role-PO     { background:#d1fae5; color:#065f46; }

        /* ── Stat cards ──────────────────────────────────────────── */
        .stat-card {
            background:#fff; border-radius:12px; padding:1.2rem 1.4rem;
            box-shadow:0 1px 4px rgba(0,0,0,.07); border-left:4px solid;
            transition:transform .2s, box-shadow .2s;
        }
        .stat-card:hover { transform:translateY(-3px); box-shadow:0 6px 18px rgba(0,0,0,.1); }
        .stat-lbl { font-size:.72rem; color:#64748b; font-weight:600;
            text-transform:uppercase; letter-spacing:.5px; margin-bottom:.4rem; }
        .stat-val { font-size:2.1rem; font-weight:800; line-height:1; margin-bottom:.25rem; }
        .stat-sub { font-size:.72rem; color:#94a3b8; }
        .sc-blue   { border-color:#3b82f6; } .sc-blue   .stat-val { color:#2563eb; }
        .sc-amber  { border-color:#f59e0b; } .sc-amber  .stat-val { color:#d97706; }
        .sc-green  { border-color:#10b981; } .sc-green  .stat-val { color:#059669; }
        .sc-red    { border-color:#ef4444; } .sc-red    .stat-val { color:#dc2626; }
        .sc-orange { border-color:#f97316; } .sc-orange .stat-val { color:#ea580c; }
        .sc-violet { border-color:#8b5cf6; } .sc-violet .stat-val { color:#7c3aed; }

        /* ── Action cards ────────────────────────────────────────── */
        .action-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(200px,1fr)); gap:1.2rem; }
        .action-card {
            background:#fff; border-radius:12px; padding:1.5rem 1.2rem;
            text-align:center; box-shadow:0 1px 4px rgba(0,0,0,.07);
            transition:transform .2s, box-shadow .2s; text-decoration:none;
        }
        .action-card:hover { transform:translateY(-3px); box-shadow:0 6px 18px rgba(0,0,0,.1); }
        .action-card .ac-icon { font-size:2.2rem; margin-bottom:.75rem; }
        .action-card .ac-title { font-weight:700; color:#0f172a; font-size:.9rem; margin-bottom:.3rem; }
        .action-card .ac-sub   { font-size:.78rem; color:#64748b; }
        .sec-label { font-size:.72rem; font-weight:700; color:#94a3b8;
            text-transform:uppercase; letter-spacing:.8px; margin-bottom:.9rem; }
    </style>
</head>
<body>
<div class="pras-wrap">

<!-- ═══ SIDEBAR ═══ -->
<aside class="sidebar">
    <div class="sb-brand">
        <div class="logo">📋</div>
        <div class="sys-abbr">PRAS</div>
        <div class="sys-name">Purchase Requisition<br>Approval System</div>
    </div>

    <a class="sb-link active" href="<%= request.getContextPath() %>/dashboard">
        <span class="ico">🏠</span> Dashboard
    </a>
    <a class="sb-link" href="<%= request.getContextPath() %>/requisition">
        <span class="ico">📄</span> Requisitions
    </a>
    <% if (!"STAFF".equals(role)) { %>
    <a class="sb-link" href="<%= request.getContextPath() %>/approval">
        <span class="ico">✅</span> Approvals
    </a>
    <% } %>
    <a class="sb-link" href="<%= request.getContextPath() %>/history">
        <span class="ico">📜</span> History
    </a>

    <div class="sb-spacer"></div>
    <div class="sb-user">
        <div class="name"><%= user.getFullName() %></div>
        <div class="sub">
            <%= role.equals("Procurement Officer") ? "Procurement Officer" : role %>
            <% if (user.getDepartmentName() != null && !user.getDepartmentName().isEmpty()) { %>
            &bull; <%= user.getDepartmentName() %>
            <% } %>
        </div>
    </div>
    <a class="sb-link sb-logout" href="<%= request.getContextPath() %>/logout">
        <span class="ico">🚪</span> Logout
    </a>
</aside>

<!-- ═══ MAIN ═══ -->
<main class="pras-main">

    <!-- Page header -->
    <div class="page-hdr">
        <h4>Welcome, <%= user.getFullName() %></h4>
        <span class="role-pill <%= "Procurement Officer".equals(role) ? "role-PO" : "role-" + role %>">
            <%= "Procurement Officer".equals(role) ? "Procurement Officer" : role %>
        </span>
        <% if (user.getStaffRole() != null && !user.getStaffRole().isEmpty()) { %>
        <span class="ms-2" style="font-size:.8rem; color:#64748b;">
            <%= user.getStaffRole() %>
        </span>
        <% } %>
        <% if (user.getDepartmentName() != null && !"All Departments".equals(user.getDepartmentName())) { %>
        <span class="ms-2" style="font-size:.8rem; color:#64748b;">
            &bull; <%= user.getDepartmentName() %>
        </span>
        <% } %>
    </div>

    <!-- ── STAFF dashboard ── -->
    <% if ("STAFF".equals(role)) {
        int myTotal    = intAttr.apply("myTotal");
        int myPending  = intAttr.apply("myPending");
        int myApproved = intAttr.apply("myApproved");
        int myRejected = intAttr.apply("myRejected");
    %>
    <div class="sec-label">Your Requisitions</div>
    <div class="row g-3 mb-4">
        <div class="col-6 col-xl-3"><div class="stat-card sc-blue">
            <div class="stat-lbl">Total Submitted</div>
            <div class="stat-val"><%= myTotal %></div>
            <div class="stat-sub">All time</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-amber">
            <div class="stat-lbl">Pending</div>
            <div class="stat-val"><%= myPending %></div>
            <div class="stat-sub">Awaiting decision</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-green">
            <div class="stat-lbl">Approved</div>
            <div class="stat-val"><%= myApproved %></div>
            <div class="stat-sub">Fully approved</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-red">
            <div class="stat-lbl">Rejected</div>
            <div class="stat-val"><%= myRejected %></div>
            <div class="stat-sub">Not approved</div>
        </div></div>
    </div>
    <div class="sec-label">Quick Actions</div>
    <div class="action-grid">
        <a href="<%= request.getContextPath() %>/requisition" class="action-card">
            <div class="ac-icon">📝</div>
            <div class="ac-title">New Requisition</div>
            <div class="ac-sub">Submit a purchase request</div>
        </a>
        <a href="<%= request.getContextPath() %>/requisition" class="action-card">
            <div class="ac-icon">📄</div>
            <div class="ac-title">My Requests</div>
            <div class="ac-sub">View your submissions</div>
        </a>
        <a href="<%= request.getContextPath() %>/history" class="action-card">
            <div class="ac-icon">📜</div>
            <div class="ac-title">My History</div>
            <div class="ac-sub">All statuses</div>
        </a>
    </div>

    <!-- ── HOD dashboard ── -->
    <% } else if ("HOD".equals(role)) {
        int deptTotal      = intAttr.apply("deptTotal");
        int deptPendingHOD = intAttr.apply("deptPendingHOD");
        int deptApproved   = intAttr.apply("deptApproved");
        int deptRejected   = intAttr.apply("deptRejected");
    %>
    <div class="sec-label"><%= user.getDepartmentName() %> Overview</div>
    <div class="row g-3 mb-4">
        <div class="col-6 col-xl-3"><div class="stat-card sc-blue">
            <div class="stat-lbl">Department Total</div>
            <div class="stat-val"><%= deptTotal %></div>
            <div class="stat-sub">All requisitions</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-amber">
            <div class="stat-lbl">Awaiting Your Approval</div>
            <div class="stat-val"><%= deptPendingHOD %></div>
            <div class="stat-sub">Pending_HOD</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-green">
            <div class="stat-lbl">Approved</div>
            <div class="stat-val"><%= deptApproved %></div>
            <div class="stat-sub">Fully approved</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-red">
            <div class="stat-lbl">Rejected</div>
            <div class="stat-val"><%= deptRejected %></div>
            <div class="stat-sub">Not approved</div>
        </div></div>
    </div>
    <div class="sec-label">Quick Actions</div>
    <div class="action-grid">
        <a href="<%= request.getContextPath() %>/approval" class="action-card">
            <div class="ac-icon">✅</div>
            <div class="ac-title">Pending Approvals</div>
            <div class="ac-sub"><%= deptPendingHOD %> awaiting your decision</div>
        </a>
        <a href="<%= request.getContextPath() %>/requisition" class="action-card">
            <div class="ac-icon">📄</div>
            <div class="ac-title">Dept Requisitions</div>
            <div class="ac-sub">View department requests</div>
        </a>
        <a href="<%= request.getContextPath() %>/history" class="action-card">
            <div class="ac-icon">📜</div>
            <div class="ac-title">Dept History</div>
            <div class="ac-sub">Full department history</div>
        </a>
    </div>

    <!-- ── Procurement Officer dashboard ── -->
    <% } else {
        int sysTotal          = intAttr.apply("sysTotal");
        int sysPendingProcure = intAttr.apply("sysPendingProcure");
        int sysApproved       = intAttr.apply("sysApproved");
        int sysRejected       = intAttr.apply("sysRejected");
    %>
    <div class="sec-label">System Overview — All Departments</div>
    <div class="row g-3 mb-4">
        <div class="col-6 col-xl-3"><div class="stat-card sc-blue">
            <div class="stat-lbl">System Total</div>
            <div class="stat-val"><%= sysTotal %></div>
            <div class="stat-sub">All departments</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-orange">
            <div class="stat-lbl">Awaiting Procurement</div>
            <div class="stat-val"><%= sysPendingProcure %></div>
            <div class="stat-sub">HOD approved; your action needed</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-green">
            <div class="stat-lbl">Fully Approved</div>
            <div class="stat-val"><%= sysApproved %></div>
            <div class="stat-sub">Process complete</div>
        </div></div>
        <div class="col-6 col-xl-3"><div class="stat-card sc-red">
            <div class="stat-lbl">Rejected</div>
            <div class="stat-val"><%= sysRejected %></div>
            <div class="stat-sub">Any stage</div>
        </div></div>
    </div>
    <div class="sec-label">Quick Actions</div>
    <div class="action-grid">
        <a href="<%= request.getContextPath() %>/approval" class="action-card">
            <div class="ac-icon">✅</div>
            <div class="ac-title">Final Approvals</div>
            <div class="ac-sub"><%= sysPendingProcure %> awaiting your decision</div>
        </a>
        <a href="<%= request.getContextPath() %>/history" class="action-card">
            <div class="ac-icon">📜</div>
            <div class="ac-title">Full History</div>
            <div class="ac-sub">All departments, all statuses</div>
        </a>
        <a href="<%= request.getContextPath() %>/requisition" class="action-card">
            <div class="ac-icon">📋</div>
            <div class="ac-title">Pending Queue</div>
            <div class="ac-sub">View Pending_Procurement list</div>
        </a>
    </div>
    <% } %>

</main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
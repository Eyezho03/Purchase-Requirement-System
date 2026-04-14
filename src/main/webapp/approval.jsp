<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.StaffBean, model.RequisitionBean, model.ApprovalBean, java.util.List" %>
<%
    StaffBean user = (StaffBean) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }

    RequisitionBean   req         = (RequisitionBean)   request.getAttribute("requisition");
    List<ApprovalBean> hist       = (List<ApprovalBean>) request.getAttribute("approvalHistory");
    List<RequisitionBean> pending = (List<RequisitionBean>) request.getAttribute("pendingList");
    String successMsg = (String) request.getAttribute("successMsg");
    String errorMsg   = (String) request.getAttribute("errorMsg");
    String role       = user.getRole();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Approvals — PRAS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body{background:#f1f5f9;font-family:'Segoe UI',sans-serif;}
        .pras-wrap{display:flex;min-height:100vh;}
        .sidebar{width:230px;min-width:230px;background:linear-gradient(180deg,#0f172a,#1e3a5f);
            display:flex;flex-direction:column;padding:1.5rem 1rem;}
        .sb-brand{text-align:center;color:#fff;padding-bottom:1.2rem;
            border-bottom:1px solid rgba(255,255,255,.08);margin-bottom:1.2rem;}
        .sb-brand .logo{font-size:1.8rem;} .sb-brand .abbr{font-size:1rem;font-weight:800;color:#60a5fa;}
        .sb-brand .name{font-size:.72rem;color:#94a3b8;line-height:1.3;}
        .sb-link{display:flex;align-items:center;gap:.6rem;color:#94a3b8;text-decoration:none;
            padding:.6rem .9rem;border-radius:8px;font-size:.85rem;margin-bottom:.15rem;transition:all .15s;}
        .sb-link:hover,.sb-link.active{background:rgba(255,255,255,.1);color:#fff;}
        .sb-link .ico{width:20px;text-align:center;}
        .sb-spacer{flex:1;}
        .sb-user{padding:.7rem .9rem;border-top:1px solid rgba(255,255,255,.07);margin-top:.5rem;}
        .sb-user .nm{color:#cbd5e1;font-size:.8rem;font-weight:600;}
        .sb-user .sb{color:#64748b;font-size:.72rem;}
        .sb-logout{color:#f87171 !important;}
        .sb-logout:hover{background:rgba(248,113,113,.12) !important;}
        .pras-main{flex:1;padding:2rem 2.5rem;overflow-y:auto;min-width:0;}

        /* Alerts */
        .a-success{background:#f0fdf4;border:1.5px solid #86efac;color:#166534;
            border-radius:9px;padding:.8rem 1.1rem;margin-bottom:1rem;font-size:.87rem;}
        .a-error{background:#fef2f2;border:1.5px solid #fca5a5;color:#991b1b;
            border-radius:9px;padding:.8rem 1.1rem;margin-bottom:1rem;font-size:.87rem;}

        /* Cards */
        .prs-card{background:#fff;border-radius:12px;box-shadow:0 1px 3px rgba(0,0,0,.07);margin-bottom:1.4rem;}
        .prs-card .ch{padding:.9rem 1.3rem;border-bottom:1px solid #f1f5f9;
            display:flex;justify-content:space-between;align-items:center;}
        .prs-card .ch h6{margin:0;font-weight:700;color:#0f172a;font-size:.9rem;}
        .prs-card .cb{padding:1.3rem;}

        /* Detail grid */
        .dl{font-size:.72rem;color:#64748b;font-weight:600;text-transform:uppercase;
            letter-spacing:.3px;margin-bottom:.2rem;}
        .dv{font-size:.9rem;color:#0f172a;font-weight:500;}
        .total-val{font-size:1.4rem;font-weight:800;color:#2563eb;}

        /* Status badges */
        .sb{padding:.28rem .75rem;border-radius:20px;font-size:.7rem;font-weight:700;display:inline-block;}
        .sb-ph{background:#fef3c7;color:#92400e;} .sb-ha{background:#dbeafe;color:#1e40af;}
        .sb-pp{background:#fde8d8;color:#9a3412;} .sb-app{background:#d1fae5;color:#065f46;}
        .sb-rej{background:#fee2e2;color:#991b1b;}

        /* Timeline */
        .tl-item{display:flex;gap:1rem;margin-bottom:1.2rem;}
        .tl-dot-col{display:flex;flex-direction:column;align-items:center;}
        .tl-dot{width:36px;height:36px;border-radius:50%;display:flex;align-items:center;
            justify-content:center;font-size:1rem;flex-shrink:0;}
        .dot-a{background:#d1fae5;color:#059669;} .dot-r{background:#fee2e2;color:#dc2626;}
        .tl-line{width:2px;background:#e2e8f0;flex:1;margin-top:.3rem;}
        .tl-body{flex:1;padding-bottom:.4rem;}
        .tl-who{font-weight:700;color:#0f172a;font-size:.85rem;}
        .tl-when{font-size:.73rem;color:#94a3b8;margin-left:.5rem;}
        .tl-dec{font-size:.8rem;margin-top:.25rem;}

        /* Decision form */
        .dec-card{background:#fff;border-radius:12px;box-shadow:0 1px 3px rgba(0,0,0,.07);
            border:2px solid #f59e0b;overflow:hidden;margin-bottom:1.4rem;}
        .dec-head{background:linear-gradient(135deg,#b45309,#f59e0b);padding:1rem 1.3rem;}
        .dec-head h6{margin:0;font-weight:700;color:#fff;font-size:.9rem;}
        .dec-body{padding:1.3rem;}
        .btn-approve{background:linear-gradient(135deg,#059669,#34d399);color:#fff;border:none;
            border-radius:8px;padding:.65rem 2rem;font-size:.9rem;font-weight:700;cursor:pointer;
            transition:opacity .2s;}
        .btn-approve:hover{opacity:.88;}
        .btn-reject{background:linear-gradient(135deg,#dc2626,#f87171);color:#fff;border:none;
            border-radius:8px;padding:.65rem 2rem;font-size:.9rem;font-weight:700;cursor:pointer;
            transition:opacity .2s;}
        .btn-reject:hover{opacity:.88;}
        textarea.form-control{border:1.5px solid #e2e8f0;border-radius:8px;}
        textarea.form-control:focus{border-color:#2563eb;box-shadow:0 0 0 3px rgba(37,99,235,.12);}

        /* List table */
        table thead th{background:#0f172a;color:#fff;font-size:.73rem;font-weight:600;
            text-transform:uppercase;letter-spacing:.4px;padding:.7rem .9rem;border:none;white-space:nowrap;}
        table tbody td{padding:.7rem .9rem;border-color:#f1f5f9;font-size:.85rem;vertical-align:middle;}
        table tbody tr:hover{background:#f8fafc;}
        .btn-review{background:linear-gradient(135deg,#1e3a5f,#2563eb);color:#fff;border:none;
            border-radius:6px;padding:.28rem .75rem;font-size:.75rem;font-weight:600;text-decoration:none;}
        .btn-review:hover{opacity:.85;color:#fff;}
        .empty{padding:3rem;text-align:center;color:#94a3b8;}
        .empty .ei{font-size:2.4rem;margin-bottom:.7rem;}
        .back-link{color:#2563eb;text-decoration:none;font-size:.84rem;font-weight:600;}
        .back-link:hover{text-decoration:underline;}
    </style>
</head>
<body>
<div class="pras-wrap">

<!-- SIDEBAR -->
<aside class="sidebar">
    <div class="sb-brand">
        <div class="logo">📋</div>
        <div class="abbr">PRAS</div>
        <div class="name">Purchase Requisition<br>Approval System</div>
    </div>
    <a class="sb-link" href="<%= request.getContextPath() %>/dashboard"><span class="ico">🏠</span> Dashboard</a>
    <a class="sb-link" href="<%= request.getContextPath() %>/requisition"><span class="ico">📄</span> Requisitions</a>
    <a class="sb-link active" href="<%= request.getContextPath() %>/approval"><span class="ico">✅</span> Approvals</a>
    <a class="sb-link" href="<%= request.getContextPath() %>/history"><span class="ico">📜</span> History</a>
    <div class="sb-spacer"></div>
    <div class="sb-user">
        <div class="nm"><%= user.getFullName() %></div>
        <div class="sb"><%= role %></div>
    </div>
    <a class="sb-link sb-logout" href="<%= request.getContextPath() %>/logout"><span class="ico">🚪</span> Logout</a>
</aside>

<!-- MAIN -->
<main class="pras-main">
    <% if (successMsg != null) { %><div class="a-success">✅ <%= successMsg %></div><% } %>
    <% if (errorMsg   != null) { %><div class="a-error">❌ <%= errorMsg %></div><% } %>

    <!-- ═══ DETAIL VIEW ═══ -->
    <% if (req != null) { %>

    <div class="d-flex align-items-center gap-3 mb-3">
        <a href="<%= request.getContextPath() %>/approval" class="back-link">← Back to List</a>
        <h5 class="mb-0 fw-bold">Requisition Detail</h5>
    </div>

    <!-- Info card -->
    <div class="prs-card">
        <%
            String sc = "sb ";
            switch (req.getStatus()) {
                case "Pending_HOD":         sc += "sb-ph";  break;
                case "HOD_Approved":        sc += "sb-ha";  break;
                case "Pending_Procurement": sc += "sb-pp";  break;
                case "Approved":            sc += "sb-app"; break;
                default:                    sc += "sb-rej";
            }
        %>
        <div class="ch">
            <h6>#<%= req.getRequisitionId() %> — <%= req.getItemName() %></h6>
            <span class="<%= sc %>"><%= req.getStatus().replace("_"," ") %></span>
        </div>
        <div class="cb">
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="mb-3"><div class="dl">Submitted By</div>
                        <div class="dv"><strong><%= req.getStaffName() %></strong></div></div>
                    <div class="mb-3"><div class="dl">Department</div>
                        <div class="dv"><%= req.getDepartmentName() %></div></div>
                    <div><div class="dl">Item / Service</div>
                        <div class="dv"><%= req.getItemName() %></div></div>
                </div>
                <div class="col-md-4">
                    <div class="mb-3"><div class="dl">Quantity</div>
                        <div class="dv"><%= req.getQuantity() %></div></div>
                    <div class="mb-3"><div class="dl">Unit Cost (KES)</div>
                        <div class="dv"><%= String.format("%,.2f", req.getUnitCost()) %></div></div>
                    <div><div class="dl">Total Cost (KES)</div>
                        <div class="total-val"><%= String.format("%,.2f", req.getTotalCost()) %></div></div>
                </div>
                <div class="col-md-4">
                    <div class="mb-3"><div class="dl">Date Submitted</div>
                        <div class="dv" style="font-size:.82rem"><%= req.getCreatedDate() %></div></div>
                    <div><div class="dl">Purpose</div>
                        <div class="dv" style="color:#64748b; font-size:.83rem">
                            <%= req.getPurpose() != null ? req.getPurpose() : "Not specified" %>
                        </div></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Approval History -->
    <div class="prs-card">
        <div class="ch"><h6>📜 Decision History</h6></div>
        <div class="cb">
            <% if (hist == null || hist.isEmpty()) { %>
            <div style="color:#94a3b8; font-size:.85rem">
                No decisions yet. Awaiting
                <strong>
                    <%= "Pending_HOD".equals(req.getStatus()) ? "HOD" : "Procurement Officer" %>
                </strong> review.
            </div>
            <% } else {
                   for (int i = 0; i < hist.size(); i++) {
                       ApprovalBean a = hist.get(i);
                       boolean isApproved = "Approved".equals(a.getDecision());
                       boolean last = (i == hist.size()-1);
            %>
            <div class="tl-item">
                <div class="tl-dot-col">
                    <div class="tl-dot <%= isApproved ? "dot-a" : "dot-r" %>">
                        <%= isApproved ? "✅" : "❌" %>
                    </div>
                    <% if (!last) { %><div class="tl-line"></div><% } %>
                </div>
                <div class="tl-body">
                    <div>
                        <span class="tl-who"><%= a.getApproverName() %></span>
                        <span class="tl-when"><%= a.getApprovalDate() %></span>
                    </div>
                    <div class="tl-dec">
                        <span class="badge bg-secondary me-1"><%= a.getApprovalStage() %></span>
                        <strong style="color:<%= isApproved ? "#059669" : "#dc2626" %>">
                            <%= a.getDecision() %>
                        </strong>
                        <% if (a.getComment() != null && !a.getComment().isEmpty()) { %>
                        <span style="color:#64748b; font-style:italic; font-size:.8rem">
                            — "<%= a.getComment() %>"
                        </span>
                        <% } %>
                    </div>
                </div>
            </div>
            <%     }
               } %>
        </div>
    </div>

    <!-- Decision form -->
    <%
        boolean canDecideHOD =
            "HOD".equals(role) &&
            "Pending_HOD".equals(req.getStatus()) &&
            req.getDepartmentId() == user.getDepartmentId();

        boolean canDecidePO =
            "Procurement Officer".equals(role) &&
            "Pending_Procurement".equals(req.getStatus());
    %>
    <% if (canDecideHOD || canDecidePO) { %>
    <div class="dec-card">
        <div class="dec-head">
            <h6>⚖️ Your Decision
                — <%= canDecideHOD ? "HOD Approval Stage" : "Procurement Officer Final Approval" %></h6>
        </div>
        <div class="dec-body">
            <form id="decForm"
                  action="<%= request.getContextPath() %>/approval"
                  method="post"
                  onsubmit="return confirmDec(event)">

                <input type="hidden" name="requisitionId" value="<%= req.getRequisitionId() %>">

                <div class="mb-3">
                    <label class="form-label fw-semibold">
                        Comment <small class="text-muted">(optional, max 500 chars)</small>
                    </label>
                    <textarea class="form-control" name="comment" id="cmnt"
                              rows="3" maxlength="500"
                              placeholder="Add remarks about your decision..."></textarea>
                    <div class="d-flex justify-content-between mt-1">
                        <small class="text-muted">
                            <% if (canDecideHOD) { %>
                            Approving will move this to the Procurement Officer for final review.
                            <% } else { %>
                            Approving will mark this requisition as FULLY APPROVED.
                            <% } %>
                        </small>
                        <small class="text-muted"><span id="cc">0</span>/500</small>
                    </div>
                </div>

                <div class="d-flex gap-3">
                    <button type="submit" name="decision" value="Approved" class="btn-approve">
                        ✅ Approve
                    </button>
                    <button type="submit" name="decision" value="Rejected" class="btn-reject">
                        ❌ Reject
                    </button>
                </div>
            </form>
        </div>
    </div>
    <% } else if ("Approved".equals(req.getStatus()) || "Rejected".equals(req.getStatus())) { %>
    <div style="background:#f8fafc;border-radius:10px;padding:1.1rem 1.4rem;color:#64748b;font-size:.85rem;">
        This requisition is finalised (Status: <strong><%= req.getStatus() %></strong>).
        No further action required.
    </div>
    <% } else if ("HOD_Approved".equals(req.getStatus()) && !"Procurement Officer".equals(role)) { %>
    <div style="background:#dbeafe;border-radius:10px;padding:1.1rem 1.4rem;color:#1e40af;font-size:.85rem;">
        This requisition has been approved by the HOD and is now awaiting Procurement Officer review.
    </div>
    <% } %>

    <!-- ═══ LIST VIEW ═══ -->
    <% } else { %>

    <div class="mb-3">
        <h5 class="fw-bold mb-1">✅ Approvals</h5>
        <p style="color:#64748b; font-size:.83rem; margin:0">
            <% if ("HOD".equals(role))
                   out.print("Pending_HOD requisitions from " + user.getDepartmentName());
               else if ("Procurement Officer".equals(role))
                   out.print("Pending_Procurement requisitions from all departments");
               else
                   out.print("Your requisitions and their approval status"); %>
        </p>
    </div>

    <div class="prs-card" style="overflow:hidden">
        <div class="table-responsive">
            <table class="table mb-0">
                <thead>
                    <tr>
                        <th>#</th><th>Item</th><th>Submitted By</th><th>Department</th>
                        <th>Total (KES)</th><th>Status</th><th>Date</th><th>Action</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (pending != null && !pending.isEmpty()) {
                        for (RequisitionBean r : pending) {
                            String sc2 = "sb ";
                            switch (r.getStatus()) {
                                case "Pending_HOD":         sc2 += "sb-ph";  break;
                                case "HOD_Approved":        sc2 += "sb-ha";  break;
                                case "Pending_Procurement": sc2 += "sb-pp";  break;
                                case "Approved":            sc2 += "sb-app"; break;
                                default:                    sc2 += "sb-rej";
                            }
                %>
                <tr>
                    <td style="color:#94a3b8;font-size:.78rem"><%= r.getRequisitionId() %></td>
                    <td><strong><%= r.getItemName() %></strong></td>
                    <td><%= r.getStaffName() %></td>
                    <td style="font-size:.82rem;color:#64748b"><%= r.getDepartmentName() %></td>
                    <td><strong><%= String.format("%,.2f", r.getTotalCost()) %></strong></td>
                    <td><span class="<%= sc2 %>"><%= r.getStatus().replace("_"," ") %></span></td>
                    <td style="font-size:.75rem;color:#94a3b8;white-space:nowrap"><%= r.getCreatedDate() %></td>
                    <td>
                        <a href="<%= request.getContextPath() %>/approval?id=<%= r.getRequisitionId() %>"
                           class="btn-review">
                            <%= "STAFF".equals(role) ? "View" : "Review" %>
                        </a>
                    </td>
                </tr>
                <%      }
                    } else { %>
                <tr><td colspan="8">
                    <div class="empty">
                        <div class="ei">🎉</div>
                        <div style="font-weight:600;color:#475569;font-size:.9rem">All caught up!</div>
                        <div style="font-size:.8rem">No pending items.</div>
                    </div>
                </td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
    <% } %>

</main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function confirmDec(e) {
        const btn = e.submitter;
        if (!btn) return true;
        const msg = btn.value === 'Approved'
            ? 'Approve this requisition? It will move to the next stage.'
            : 'Reject this requisition? This action cannot be undone.';
        if (!confirm(msg)) { e.preventDefault(); return false; }
        return true;
    }
    const ca = document.getElementById('cmnt');
    const cc = document.getElementById('cc');
    if (ca && cc) ca.addEventListener('input', () => cc.textContent = ca.value.length);
</script>
</body>
</html>
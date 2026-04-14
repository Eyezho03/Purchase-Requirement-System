<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // If already authenticated, bypass login
    if (session.getAttribute("user") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
    String errorMsg  = (String) request.getAttribute("errorMsg");
    String lastEmail = (String) request.getAttribute("lastEmail");
    if (lastEmail == null) lastEmail = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login — Purchase Requisition Approval System (PRAS)</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        *  { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #0f172a 0%, #1e3a5f 55%, #1d4ed8 100%);
            display: flex; align-items: center; justify-content: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        /* ── Card ─────────────────────────────────────────────────── */
        .login-wrap { width: 100%; max-width: 420px; padding: 1rem; }
        .login-card {
            background: #fff;
            border-radius: 18px;
            box-shadow: 0 30px 80px rgba(0,0,0,.4);
            overflow: hidden;
        }
        .login-header {
            background: linear-gradient(135deg, #1e3a5f, #1d4ed8);
            padding: 2rem 2rem 1.6rem;
            text-align: center; color: #fff;
        }
        .login-header .system-icon {
            width: 60px; height: 60px; border-radius: 14px;
            background: rgba(255,255,255,.18); backdrop-filter: blur(4px);
            display: flex; align-items: center; justify-content: center;
            font-size: 1.8rem; margin: 0 auto 1rem;
        }
        .login-header h1 { font-size: 1.15rem; font-weight: 700; margin-bottom: .3rem; }
        .login-header p  { font-size: .8rem; opacity: .8; margin: 0; }
        .login-body { padding: 2rem; }

        /* ── Form ─────────────────────────────────────────────────── */
        .form-label { font-size: .82rem; font-weight: 600; color: #374151; margin-bottom: .35rem; }
        .form-control {
            border: 1.5px solid #e2e8f0; border-radius: 9px;
            padding: .6rem .9rem; font-size: .9rem;
            transition: border-color .2s, box-shadow .2s;
        }
        .form-control:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37,99,235,.15);
            outline: none;
        }
        .field-err { color: #dc2626; font-size: .78rem; margin-top: .3rem; display: none; }

        /* ── Alert ────────────────────────────────────────────────── */
        .server-alert {
            background: #fef2f2; border: 1px solid #fecaca;
            color: #991b1b; border-radius: 9px;
            padding: .7rem 1rem; font-size: .85rem; margin-bottom: 1.2rem;
        }

        /* ── Submit button ────────────────────────────────────────── */
        .btn-signin {
            background: linear-gradient(135deg, #1e3a5f, #2563eb);
            color: #fff; border: none; border-radius: 9px;
            width: 100%; padding: .75rem; font-size: .95rem; font-weight: 600;
            letter-spacing: .4px; cursor: pointer;
            transition: opacity .2s, transform .1s;
            margin-top: .25rem;
        }
        .btn-signin:hover  { opacity: .9; transform: translateY(-1px); }
        .btn-signin:active { transform: translateY(0); }

        /* ── Footer ───────────────────────────────────────────────── */
        .login-footer {
            text-align: center; padding: 1.2rem;
            font-size: .75rem; color: #94a3b8;
            border-top: 1px solid #f1f5f9;
        }
    </style>
</head>
<body>
<div class="login-wrap">
    <div class="login-card">

        <!-- Header -->
        <div class="login-header">
            <div class="system-icon">📋</div>
            <h1>Purchase Requisition Approval System</h1>
            <p>PRAS — Sign in to your account</p>
        </div>

        <!-- Body -->
        <div class="login-body">

            <!-- Server error -->
            <% if (errorMsg != null) { %>
            <div class="server-alert">⚠ <%= errorMsg %></div>
            <% } %>

            <form id="loginForm"
                  action="<%= request.getContextPath() %>/login"
                  method="post"
                  onsubmit="return validateLogin(event)">

                <div class="mb-3">
                    <label for="email" class="form-label">Email Address</label>
                    <input type="email" id="email" name="email"
                           class="form-control"
                           value="<%= lastEmail %>"
                           placeholder="yourname@gmail.com"
                           autocomplete="email">
                    <div class="field-err" id="emailErr"></div>
                </div>

                <div class="mb-4">
                    <label for="password" class="form-label">Password</label>
                    <div style="position:relative">
                        <input type="password" id="password" name="password"
                               class="form-control" placeholder="Enter your password"
                               autocomplete="current-password"
                               style="padding-right:2.8rem">
                        <button type="button"
                                onclick="togglePwd()"
                                style="position:absolute; right:10px; top:50%; transform:translateY(-50%);
                                       background:none; border:none; cursor:pointer; font-size:1rem; color:#64748b"
                                title="Show / hide password">👁</button>
                    </div>
                    <div class="field-err" id="passErr"></div>
                </div>

                <button type="submit" class="btn-signin">Sign In →</button>
            </form>
        </div>

        <div class="login-footer">
            Purchase Requisition Approval System (PRAS) &copy; <%= java.time.Year.now().getValue() %>
        </div>
    </div>
</div>

<script>
    function validateLogin(e) {
        let ok = true;
        const email   = document.getElementById('email').value.trim();
        const pass    = document.getElementById('password').value;
        const eErr    = document.getElementById('emailErr');
        const pErr    = document.getElementById('passErr');
        eErr.style.display = 'none';
        pErr.style.display = 'none';

        if (!email) {
            eErr.textContent = 'Email address is required.';
            eErr.style.display = 'block'; ok = false;
        } else if (!email.endsWith('@gmail.com')) {
            eErr.textContent = 'Only @gmail.com email addresses are accepted.';
            eErr.style.display = 'block'; ok = false;
        }

        if (!pass) {
            pErr.textContent = 'Password is required.';
            pErr.style.display = 'block'; ok = false;
        } else if (pass.length < 6) {
            pErr.textContent = 'Password must be at least 6 characters.';
            pErr.style.display = 'block'; ok = false;
        }
        if (!ok) e.preventDefault();
        return ok;
    }

    function togglePwd() {
        const p = document.getElementById('password');
        p.type = p.type === 'password' ? 'text' : 'password';
    }
</script>
</body>
</html>
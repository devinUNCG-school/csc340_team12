<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AutoAid - Mechanic Dashboard</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
body { color: #1a1a1a; background: #f6f7f9; }
nav { display: flex; justify-content: space-between; align-items: center; padding: 20px 60px; border-bottom: 1px solid #eee; background: #fff; }
.logo { font-size: 24px; font-weight: 700; color: #1e3a5f; text-decoration: none; }
.logo span { color: #e8590c; }
.logo small { font-size: 14px; color: #777; font-weight: 400; }
.nav-links { display: flex; align-items: center; gap: 30px; }
.nav-links a { text-decoration: none; font-weight: 500; color: #333; }
.nav-links a.active { color: #e8590c; }
.profile-badge { width: 38px; height: 38px; border-radius: 50%; background: #10151c; display: flex; align-items: center; justify-content: center; font-weight: 600; font-size: 14px; }
.nav-links a.profile-badge { color: #fff; }
.page-wrap { max-width: 1100px; margin: 0 auto; padding: 40px 20px 80px; }
h1 { font-size: 26px; margin-bottom: 6px; }
h2 { font-size: 18px; margin-bottom: 14px; }
.subtitle { color: #777; font-size: 14px; margin-bottom: 24px; }
.stats-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 24px; }
@media (max-width: 800px) { .stats-row { grid-template-columns: repeat(2, 1fr); } }
.stat { background: #fff; border-radius: 12px; padding: 20px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); }
.stat strong { font-size: 26px; display: block; color: #1e3a5f; }
.stat span { font-size: 13px; color: #777; }
.stat small { display: block; font-size: 12px; color: #999; margin-top: 4px; }
.insights { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 24px; }
@media (max-width: 800px) { .insights { grid-template-columns: 1fr; } }
.card { background: #fff; border-radius: 12px; padding: 24px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); }
.top-item { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #f0f0f0; font-size: 14px; }
.top-item:last-child { border-bottom: none; }
.top-item span { color: #777; }
.muted { color: #999; font-size: 14px; }
table { width: 100%; border-collapse: collapse; font-size: 14px; }
th { text-align: left; font-size: 12px; text-transform: uppercase; color: #777; padding: 10px 8px; border-bottom: 2px solid #eee; }
td { padding: 12px 8px; border-bottom: 1px solid #f0f0f0; vertical-align: top; }
td .sub { display: block; font-size: 12px; color: #999; }
.status-pill { padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; white-space: nowrap; }
.status-pending { background: #eef3fb; color: #1e3a5f; }
.status-confirmed { background: #fff4e8; color: #e8590c; }
.status-completed { background: #e8f8ee; color: #1e8449; }
.status-cancelled { background: #fdeaea; color: #c0392b; }
.actions form { display: inline; }
.act { background: #fff; border: 1px solid #ccc; color: #333; padding: 6px 10px; border-radius: 6px; font-size: 12px; font-weight: 600; cursor: pointer; margin: 2px 0; white-space: nowrap; }
.act:hover { border-color: #e8590c; color: #e8590c; }
.act.primary { background: #1e3a5f; border-color: #1e3a5f; color: #fff; }
.banner { border-radius: 8px; padding: 12px 16px; margin-bottom: 20px; font-weight: 600; }
.banner.success { background: #e7f6ec; color: #1e6b3a; border: 1px solid #b7e1c4; }
.banner.error { background: #fdecea; color: #b42318; border: 1px solid #f5c2c0; }
</style>
</head>
<body>
<nav>
<a href="/" class="logo">Auto<span>Aid</span> <small>Mechanic Portal</small></a>
<div class="nav-links">
<a href="/provider-portal/${provider.id?c}" class="active">Dashboard</a>
<a href="/provider-portal/${provider.id?c}/services">My Services</a>
<a href="/provider-portal/${provider.id?c}/reviews">Reviews</a>
<a href="/provider-portal/${provider.id?c}/profile" class="profile-badge">${(provider.name?has_content)?then(provider.name?trim[0]?upper_case, "?")}</a>
</div>
</nav>
<div class="page-wrap">
<h1>Welcome back, ${provider.name!"Mechanic"}</h1>
<p class="subtitle">Your customers, bookings and ratings at a glance.</p>
<#if success??><div class="banner success">${success}</div></#if>
<#if error??><div class="banner error">${error}</div></#if>
<div class="stats-row">
<div class="stat">
<strong>${totalBookings}</strong><span>Total bookings</span>
<small>${pending} pending · ${confirmed} confirmed · ${completed} completed · ${cancelled} cancelled</small>
</div>
<div class="stat">
<strong>${customerCount}</strong><span>Customers</span>
<small>${repeatCustomers} booked more than once</small>
</div>
<div class="stat">
<strong>${recurring}</strong><span>Recurring checkups</span>
<small>Monthly, every 3 or 6 months</small>
</div>
<div class="stat">
<strong><#if reviewCount gt 0>&#9733; ${averageRating?string("0.0")}<#else>&mdash;</#if></strong><span>Average rating</span>
<small>${reviewCount} review<#if reviewCount != 1>s</#if> · <a href="/provider-portal/${provider.id?c}/reviews">reply</a></small>
</div>
</div>
<div class="insights">
<div class="card">
<h2>Most booked services</h2>
<#if topServices?has_content>
<#list topServices as name, count>
<div class="top-item">${name}<span>${count} booking<#if count != 1>s</#if></span></div>
</#list>
<#else>
<p class="muted">No bookings yet. <a href="/provider-portal/${provider.id?c}/services">Add services</a> so customers can book you.</p>
</#if>
</div>
<div class="card">
<h2>Customer vehicles</h2>
<#if topVehicles?has_content>
<#list topVehicles as name, count>
<div class="top-item">${name}<span>${count} booking<#if count != 1>s</#if></span></div>
</#list>
<#else>
<p class="muted">Vehicles appear here once customers book you.</p>
</#if>
</div>
</div>
<div class="card">
<h2>Bookings</h2>
<#if bookings?has_content>
<table>
<thead>
<tr><th>When</th><th>Customer &amp; vehicle</th><th>Service</th><th>Issue</th><th>Status</th><th></th></tr>
</thead>
<tbody>
<#list bookings as b>
<#assign st = (b.status!"PENDING")?upper_case>
<tr>
<td>
<#if b.scheduledTime??>${dateFmt.format(b.scheduledTime)}<#else>No time set</#if>
<span class="sub">${frequencies[b.frequency!"ONE_TIME"]!"One-time service"}</span>
</td>
<td>
${(b.customer.name)!"Customer"}
<span class="sub">${(b.customer.vehicleYear?c)!} ${(b.customer.vehicleMake)!} ${(b.customer.vehicleModel)!}<#if (b.customer.phoneNumber)?has_content> · ${b.customer.phoneNumber}</#if></span>
</td>
<td>${(b.service.name)!"Service"}</td>
<td>${b.issueDescription!}</td>
<td>
<#if st == "COMPLETED"><span class="status-pill status-completed">Completed</span>
<#elseif st == "CANCELLED"><span class="status-pill status-cancelled">Cancelled</span>
<#elseif st == "CONFIRMED"><span class="status-pill status-confirmed">Confirmed</span>
<#else><span class="status-pill status-pending">Pending</span></#if>
</td>
<td class="actions">
<#if st == "PENDING">
<form action="/provider-portal/${provider.id?c}/bookings/${b.id?c}/status" method="post">
<input type="hidden" name="status" value="CONFIRMED">
<button type="submit" class="act primary">Confirm</button>
</form>
</#if>
<#if st == "PENDING" || st == "CONFIRMED">
<form action="/provider-portal/${provider.id?c}/bookings/${b.id?c}/status" method="post">
<input type="hidden" name="status" value="COMPLETED">
<button type="submit" class="act">Mark completed</button>
</form>
</#if>
</td>
</tr>
</#list>
</tbody>
</table>
<#else>
<p class="muted">No bookings yet.</p>
</#if>
</div>
</div>
</body>
</html>

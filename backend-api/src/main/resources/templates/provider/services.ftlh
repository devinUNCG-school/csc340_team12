<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AutoAid - My Services</title>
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
.page-wrap { max-width: 1000px; margin: 0 auto; padding: 40px 20px 80px; }
.layout { display: grid; grid-template-columns: 1.4fr 1fr; gap: 24px; align-items: start; }
@media (max-width: 800px) { .layout { grid-template-columns: 1fr; } }
.card { background: #fff; border-radius: 12px; padding: 28px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); }
h1 { font-size: 26px; margin-bottom: 6px; }
h2 { font-size: 18px; margin-bottom: 16px; }
.subtitle { color: #777; font-size: 14px; margin-bottom: 24px; }
.service-item { display: flex; justify-content: space-between; gap: 16px; padding: 16px 0; border-bottom: 1px solid #eee; }
.service-item:last-child { border-bottom: none; }
.service-item.archived { opacity: 0.55; }
.service-category { font-size: 12px; font-weight: 600; color: #e8590c; text-transform: uppercase; margin-bottom: 4px; }
.service-item h3 { font-size: 16px; margin-bottom: 4px; }
.service-item p { font-size: 14px; color: #666; line-height: 1.4; }
.service-side { text-align: right; flex-shrink: 0; }
.service-side strong { font-size: 18px; display: block; }
.service-side span { font-size: 13px; color: #777; display: block; margin-bottom: 8px; }
.link-btn { background: none; border: 1px solid #ccc; color: #555; padding: 6px 12px; border-radius: 6px; font-size: 13px; font-weight: 600; cursor: pointer; }
.link-btn:hover { border-color: #e8590c; color: #e8590c; }
.pill { font-size: 11px; font-weight: 700; padding: 2px 8px; border-radius: 10px; background: #eee; color: #777; margin-left: 6px; vertical-align: middle; }
.muted { color: #999; font-size: 14px; }
.field { margin-bottom: 16px; }
.field label { display: block; font-weight: 600; font-size: 14px; margin-bottom: 6px; }
.field input, .field textarea { width: 100%; padding: 11px 12px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px; }
.field textarea { min-height: 80px; resize: vertical; }
.field input:focus, .field textarea:focus { outline: none; border-color: #e8590c; }
.row { display: flex; gap: 12px; }
.row .field { flex: 1; }
.btn { background: #e8590c; color: #fff; border: none; padding: 12px 24px; border-radius: 8px; font-weight: 600; font-size: 14px; cursor: pointer; width: 100%; }
.btn:hover { background: #d14e0a; }
.banner { border-radius: 8px; padding: 12px 16px; margin-bottom: 20px; font-weight: 600; }
.banner.success { background: #e7f6ec; color: #1e6b3a; border: 1px solid #b7e1c4; }
.banner.error { background: #fdecea; color: #b42318; border: 1px solid #f5c2c0; }
.banner.error ul { margin-left: 18px; font-weight: 500; }
</style>
</head>
<body>
<nav>
<a href="/" class="logo">Auto<span>Aid</span> <small>Mechanic Portal</small></a>
<div class="nav-links">
<a href="/provider-portal/${provider.id?c}">Dashboard</a>
<a href="/provider-portal/${provider.id?c}/services" class="active">My Services</a>
<a href="/provider-portal/${provider.id?c}/reviews">Reviews</a>
<a href="/provider-portal/${provider.id?c}/profile" class="profile-badge">${(provider.name?has_content)?then(provider.name?trim[0]?upper_case, "?")}</a>
</div>
</nav>
<div class="page-wrap">
<h1>My Services</h1>
<p class="subtitle">Services you publish appear on <a href="/mechanics/${provider.id?c}">your public profile</a> and in the customer booking form.</p>
<#if success??><div class="banner success">${success}</div></#if>
<#if errors??>
<div class="banner error"><ul><#list errors as e><li>${e}</li></#list></ul></div>
</#if>
<div class="layout">
<div class="card">
<h2>Your services</h2>
<#if services?has_content>
<#list services as s>
<#assign archived = (s.status!"PUBLISHED")?upper_case == "ARCHIVED">
<div class="service-item<#if archived> archived</#if>">
<div>
<div class="service-category">${s.category!}</div>
<h3>${s.name!}<#if archived><span class="pill">Hidden</span></#if></h3>
<#if s.description?has_content><p>${s.description}</p></#if>
</div>
<div class="service-side">
<strong><#if s.price??>$${s.price?string("0.00")}</#if></strong>
<span><#if s.durationMinutes??>${s.durationMinutes} min<#else>&nbsp;</#if></span>
<form action="/provider-portal/${provider.id?c}/services/${s.id?c}/status" method="post">
<#if archived>
<input type="hidden" name="status" value="PUBLISHED">
<button type="submit" class="link-btn">Show again</button>
<#else>
<input type="hidden" name="status" value="ARCHIVED">
<button type="submit" class="link-btn">Hide</button>
</#if>
</form>
</div>
</div>
</#list>
<#else>
<p class="muted">You haven't added any services yet. Add your first one to start getting bookings.</p>
</#if>
</div>
<div class="card">
<h2>Add a service</h2>
<form action="/provider-portal/${provider.id?c}/services" method="post">
<div class="field">
<label for="name">Service name</label>
<input type="text" id="name" name="name" value="${form.name!}" placeholder="Synthetic Oil Change" maxlength="255" required>
</div>
<div class="field">
<label for="category">Category</label>
<input type="text" id="category" name="category" value="${form.category!}" list="categories" placeholder="Oil Change" maxlength="255" required>
<datalist id="categories">
<option value="Oil Change">
<option value="Brakes">
<option value="Battery">
<option value="Tires">
<option value="Diagnostics">
<option value="Detailing">
<option value="Bodywork">
<option value="Paint">
</datalist>
</div>
<div class="field">
<label for="description">Description <span style="font-weight:400;color:#999">(optional)</span></label>
<textarea id="description" name="description" maxlength="255" placeholder="What's included?">${form.description!}</textarea>
</div>
<div class="row">
<div class="field">
<label for="price">Price ($)</label>
<input type="number" id="price" name="price" value="${priceText}" min="0" step="0.01" placeholder="49.99" required>
</div>
<div class="field">
<label for="duration">Duration (min)</label>
<input type="number" id="duration" name="durationMinutes" value="${durationText}" min="1" step="1" placeholder="45">
</div>
</div>
<button type="submit" class="btn">Add Service</button>
</form>
</div>
</div>
</div>
</body>
</html>

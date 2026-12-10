<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AutoAid - <#if isNew>Join as a Mechanic<#else>My Mechanic Profile</#if></title>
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

  .page-wrap { max-width: 720px; margin: 0 auto; padding: 40px 20px 80px; }
  .card { background: #fff; border-radius: 12px; padding: 28px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); margin-bottom: 24px; }
  h1 { font-size: 26px; margin-bottom: 6px; }
  h2 { font-size: 18px; margin-bottom: 14px; }
  .subtitle { color: #777; font-size: 14px; margin-bottom: 24px; }

  .row { display: flex; gap: 16px; }
  .row .field { flex: 1; }
  .field { margin-bottom: 18px; }
  .field label { display: block; font-weight: 600; font-size: 14px; margin-bottom: 6px; }
  .field input { width: 100%; padding: 11px 12px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px; }
  .field input:focus { outline: none; border-color: #e8590c; }
  .field input[readonly] { background: #f6f7f9; color: #777; }
  .hint { font-size: 12px; color: #999; margin-top: 4px; }

  .btn { background: #e8590c; color: #fff; border: none; padding: 12px 24px; border-radius: 8px; font-weight: 600; font-size: 14px; cursor: pointer; text-decoration: none; display: inline-block; }
  .btn:hover { background: #d14e0a; }

  .banner { border-radius: 8px; padding: 12px 16px; margin-bottom: 20px; font-weight: 600; }
  .banner.success { background: #e7f6ec; color: #1e6b3a; border: 1px solid #b7e1c4; }
  .banner.error { background: #fdecea; color: #b42318; border: 1px solid #f5c2c0; }
  .banner.error ul { margin-left: 18px; font-weight: 500; }

  .account { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid #eee; }
  .account:last-child { border-bottom: none; }
  .account strong { display: block; }
  .account span { font-size: 13px; color: #777; }
  .account a { color: #e8590c; font-weight: 600; text-decoration: none; }
</style>
</head>
<body>

  <nav>
    <a href="/" class="logo">Auto<span>Aid</span> <small>Mechanic Portal</small></a>
    <div class="nav-links">
      <#if isNew>
        <a href="/mechanics">Find Mechanics</a>
        <a href="/customers/new">I'm a Customer</a>
      <#else>
        <a href="/provider-portal/${provider.id?c}">Dashboard</a>
        <a href="/provider-portal/${provider.id?c}/services">My Services</a>
        <a href="/provider-portal/${provider.id?c}/reviews">Reviews</a>
        <a href="/provider-portal/${provider.id?c}/profile" class="profile-badge">${(provider.name?has_content)?then(provider.name?trim[0]?upper_case, "?")}</a>
      </#if>
    </div>
  </nav>

  <div class="page-wrap">
    <#if success??><div class="banner success">${success}</div></#if>
    <#if errors??>
      <div class="banner error">
        <ul><#list errors as e><li>${e}</li></#list></ul>
      </div>
    </#if>

    <div class="card">
      <#if isNew>
        <h1>Join AutoAid as a Mechanic</h1>
        <p class="subtitle">Create your profile so drivers can find you and book your services.</p>
        <form action="/provider-portal" method="post">
      <#else>
        <h1>My Mechanic Profile</h1>
        <p class="subtitle">This is what customers see when they find you under <a href="/mechanics/${provider.id?c}">Find Mechanics</a>.</p>
        <form action="/provider-portal/${provider.id?c}/profile" method="post">
      </#if>

        <div class="field">
          <label for="name">Name or Business Name</label>
          <input type="text" id="name" name="name" value="${provider.name!}" placeholder="Alex Rivera" required>
        </div>

        <div class="row">
          <div class="field">
            <label for="email">Email</label>
            <#if isNew>
              <input type="email" id="email" name="email" value="${provider.email!}" placeholder="alex@example.com" required>
            <#else>
              <input type="email" id="email" value="${provider.email!}" readonly>
            </#if>
          </div>
          <div class="field">
            <label for="phone">Phone Number</label>
            <input type="tel" id="phone" name="phoneNumber" value="${provider.phoneNumber!}" placeholder="(555) 123-4567">
          </div>
        </div>

        <#if isNew>
          <div class="field">
            <label for="password">Password</label>
            <input type="password" id="password" name="password" minlength="6" required>
          </div>
        </#if>

        <div class="field">
          <label for="profession">Profession</label>
          <input type="text" id="profession" name="profession" value="${provider.profession!}" list="professions" placeholder="Mobile Mechanic" required>
          <datalist id="professions">
            <option value="Mobile Mechanic">
            <option value="Detailer">
            <option value="Body &amp; Paint Specialist">
            <option value="Tire &amp; Wheel Specialist">
            <option value="Diagnostics Specialist">
          </datalist>
        </div>

        <div class="field">
          <label for="specialties">Specialties</label>
          <input type="text" id="specialties" name="specialties" value="${specialtiesText}" placeholder="Oil Change, Brakes, Battery" required>
          <p class="hint">Separate with commas. Customers can filter mechanics by these.</p>
        </div>

        <div class="field">
          <label for="certifications">Certifications <span style="font-weight:400;color:#999">(optional)</span></label>
          <input type="text" id="certifications" name="certifications" value="${certificationsText}" placeholder="ASE Certified, EPA 609">
          <p class="hint">Separate with commas.</p>
        </div>

        <button type="submit" class="btn"><#if isNew>Create My Profile<#else>Save Changes</#if></button>
      </form>
    </div>

    <#if isNew && accounts?has_content>
      <div class="card">
        <h2>Already a mechanic on AutoAid?</h2>
        <p class="subtitle">Choose your account to open your portal.</p>
        <#list accounts as a>
          <div class="account">
            <div>
              <strong>${a.name!}</strong>
              <span>${a.profession!"Mechanic"}</span>
            </div>
            <a href="/provider-portal/${a.id?c}/profile">Open portal &rarr;</a>
          </div>
        </#list>
      </div>
    </#if>
  </div>

</body>
</html>

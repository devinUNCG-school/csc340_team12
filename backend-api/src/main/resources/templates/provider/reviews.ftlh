<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AutoAid - Reviews</title>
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

  .page-wrap { max-width: 820px; margin: 0 auto; padding: 40px 20px 80px; }
  h1 { font-size: 26px; margin-bottom: 6px; }
  .subtitle { color: #777; font-size: 14px; margin-bottom: 24px; }
  .summary { display: flex; gap: 16px; margin-bottom: 24px; }
  .stat { flex: 1; background: #fff; border-radius: 12px; padding: 20px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); }
  .stat strong { font-size: 24px; display: block; }
  .stat span { font-size: 13px; color: #777; }

  .review { background: #fff; border-radius: 12px; padding: 24px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); margin-bottom: 16px; }
  .review-head { display: flex; align-items: center; gap: 12px; margin-bottom: 8px; }
  .stars { color: #f5a623; letter-spacing: 2px; }
  .author { font-weight: 600; font-size: 14px; }
  .date { font-size: 13px; color: #999; }
  .review p { font-size: 14px; color: #444; line-height: 1.5; }
  .no-comment { color: #999; font-style: italic; }
  .reply { margin-top: 14px; padding: 12px 14px; background: #f6f7f9; border-left: 3px solid #1e3a5f; border-radius: 4px; font-size: 14px; color: #444; }
  .reply-form { margin-top: 14px; display: flex; gap: 10px; align-items: flex-start; }
  .reply-form textarea { flex: 1; min-height: 44px; padding: 10px 12px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px; resize: vertical; }
  .reply-form textarea:focus { outline: none; border-color: #e8590c; }
  .btn { background: #e8590c; color: #fff; border: none; padding: 11px 20px; border-radius: 8px; font-weight: 600; font-size: 14px; cursor: pointer; white-space: nowrap; }
  .btn:hover { background: #d14e0a; }
  .badge-new { font-size: 11px; font-weight: 700; padding: 2px 8px; border-radius: 10px; background: #fff4e8; color: #e8590c; }
  .empty { background: #fff; border-radius: 12px; padding: 40px; text-align: center; color: #777; box-shadow: 0 2px 8px rgba(0,0,0,0.05); }

  .banner { border-radius: 8px; padding: 12px 16px; margin-bottom: 20px; font-weight: 600; }
  .banner.success { background: #e7f6ec; color: #1e6b3a; border: 1px solid #b7e1c4; }
  .banner.error { background: #fdecea; color: #b42318; border: 1px solid #f5c2c0; }
</style>
</head>
<body>

  <nav>
    <a href="/" class="logo">Auto<span>Aid</span> <small>Mechanic Portal</small></a>
    <div class="nav-links">
      <a href="/provider-portal/${provider.id?c}">Dashboard</a>
      <a href="/provider-portal/${provider.id?c}/services">My Services</a>
      <a href="/provider-portal/${provider.id?c}/reviews" class="active">Reviews</a>
      <a href="/provider-portal/${provider.id?c}/profile" class="profile-badge">${(provider.name?has_content)?then(provider.name?trim[0]?upper_case, "?")}</a>
    </div>
  </nav>

  <div class="page-wrap">
    <h1>Reviews</h1>
    <p class="subtitle">Reply to customers. Your replies appear under their review on <a href="/mechanics/${provider.id?c}">your public profile</a>.</p>

    <#if success??><div class="banner success">${success}</div></#if>
    <#if error??><div class="banner error">${error}</div></#if>

    <div class="summary">
      <div class="stat"><strong>&#9733; ${averageRating?string("0.0")}</strong><span>Average rating</span></div>
      <div class="stat"><strong>${reviews?size}</strong><span>Total reviews</span></div>
      <div class="stat"><strong>${unanswered}</strong><span>Waiting for a reply</span></div>
    </div>

    <#if reviews?has_content>
      <#list reviews as r>
        <div class="review">
          <div class="review-head">
            <span class="stars"><#list 1..5 as i><#if i lte (r.rating!0)>&#9733;<#else>&#9734;</#if></#list></span>
            <span class="author">${(r.customer.name)!"Customer"}</span>
            <#if r.createdAt??><span class="date">${dateFmt.format(r.createdAt)}</span></#if>
            <#if !(r.providerReply?has_content)><span class="badge-new">Needs reply</span></#if>
          </div>
          <#if r.comment?has_content><p>${r.comment}</p><#else><p class="no-comment">No comment, rating only.</p></#if>

          <#if r.providerReply?has_content>
            <div class="reply"><strong>Your reply:</strong> ${r.providerReply}</div>
          </#if>
          <form class="reply-form" action="/provider-portal/${provider.id?c}/reviews/${r.id?c}/reply" method="post">
            <textarea name="reply" maxlength="${maxReply?c}" placeholder="<#if r.providerReply?has_content>Edit your reply<#else>Thank the customer or respond to their feedback</#if>" required></textarea>
            <button type="submit" class="btn"><#if r.providerReply?has_content>Update Reply<#else>Post Reply</#if></button>
          </form>
        </div>
      </#list>
    <#else>
      <div class="empty">No reviews yet. Reviews appear here after customers rate their bookings.</div>
    </#if>
  </div>

</body>
</html>

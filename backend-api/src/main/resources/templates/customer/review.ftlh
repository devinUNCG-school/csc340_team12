<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AutoAid - Write a Review</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
  body { color: #1a1a1a; background: #f6f7f9; }

  nav {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 20px 60px;
    border-bottom: 1px solid #eee;
    background: #fff;
  }
  .logo { font-size: 24px; font-weight: 700; color: #1e3a5f; text-decoration: none; }
  .logo span { color: #e8590c; }
  .nav-links { display: flex; align-items: center; gap: 30px; }
  .nav-links a { text-decoration: none; font-weight: 500; color: #333; }
  .profile-badge {
    width: 38px; height: 38px; border-radius: 50%;
    background: #10151c; color: #fff;
    display: flex; align-items: center; justify-content: center;
    font-weight: 600; font-size: 14px;
  }
  .nav-links a.profile-badge { color: #fff; }

  .page-wrap { max-width: 640px; margin: 0 auto; padding: 40px 20px 80px; }
  .back-link { display: inline-block; margin-bottom: 20px; color: #555; text-decoration: none; font-size: 14px; }
  .back-link:hover { color: #e8590c; }

  .card {
    background: #fff;
    border-radius: 12px;
    padding: 28px;
    box-shadow: 0 2px 8px rgba(0,0,0,0.05);
  }
  h1 { font-size: 26px; margin-bottom: 6px; }
  .subtitle { color: #777; font-size: 14px; margin-bottom: 24px; }

  .booking-summary {
    background: #f6f7f9;
    border-radius: 8px;
    padding: 16px;
    margin-bottom: 24px;
  }
  .booking-summary h3 { font-size: 16px; margin-bottom: 4px; }
  .booking-summary p { font-size: 14px; color: #666; }

  label.field-label { display: block; font-weight: 600; font-size: 14px; margin-bottom: 8px; }

  /* Star picker: radios are laid out right-to-left so hovering a star also lights the ones before it */
  .stars {
    display: inline-flex;
    flex-direction: row-reverse;
    gap: 4px;
    margin-bottom: 24px;
  }
  .stars input { position: absolute; opacity: 0; width: 0; height: 0; }
  .stars label { font-size: 36px; color: #d6d9de; cursor: pointer; line-height: 1; }
  .stars input:checked ~ label,
  .stars label:hover,
  .stars label:hover ~ label { color: #f5a623; }
  .stars input:focus-visible + label { outline: 2px solid #1e3a5f; outline-offset: 2px; border-radius: 4px; }

  textarea {
    width: 100%;
    min-height: 120px;
    padding: 12px;
    border: 1px solid #ddd;
    border-radius: 8px;
    font-size: 14px;
    resize: vertical;
    margin-bottom: 6px;
  }
  textarea:focus { outline: none; border-color: #e8590c; }
  .hint { font-size: 12px; color: #999; margin-bottom: 24px; }

  .submit-btn {
    background: #e8590c;
    color: #fff;
    border: none;
    padding: 12px 24px;
    border-radius: 8px;
    font-weight: 600;
    font-size: 14px;
    cursor: pointer;
  }
  .submit-btn:hover { background: #d14e0a; }

  .banner { border-radius: 8px; padding: 12px 16px; margin-bottom: 20px; font-weight: 600; }
  .banner.error { background: #fdecea; color: #b42318; border: 1px solid #f5c2c0; }
</style>
</head>
<body>
<#assign initials = (customer.name?has_content)?then(customer.name?trim[0]?upper_case, "?")>
<#assign chosen = (rating!0)>

  <nav>
    <a href="/" class="logo">Auto<span>Aid</span></a>
    <div class="nav-links">
      <a href="/mechanics">Find Mechanics</a>
      <a href="/customers/${customer.id?c}/bookings">My Requests</a>
      <a href="/customers/${customer.id?c}" class="profile-badge">${initials}</a>
    </div>
  </nav>

  <div class="page-wrap">
    <a href="/customers/${customer.id?c}/bookings" class="back-link">&larr; Back to My Requests</a>

    <div class="card">
      <h1>Write a Review</h1>
      <p class="subtitle">Your review is shown on the mechanic's profile so other drivers can see it.</p>

      <#if error??><div class="banner error">${error}</div></#if>

      <div class="booking-summary">
        <h3>${(booking.service.name)!"Service"} with ${(booking.provider.name)!"your mechanic"}</h3>
        <p><#if booking.scheduledTime??>${dateFmt.format(booking.scheduledTime)}</#if></p>
        <#if booking.issueDescription?has_content><p>"${booking.issueDescription}"</p></#if>
      </div>

      <form action="/customers/${customer.id?c}/bookings/${booking.id?c}/review" method="post">
        <label class="field-label">Rating</label>
        <div class="stars" role="radiogroup" aria-label="Rating">
          <#list 5..1 as i>
            <input type="radio" id="star${i}" name="rating" value="${i}" <#if chosen == i>checked</#if> <#if i == 5>required</#if>>
            <label for="star${i}" title="${i} star<#if i != 1>s</#if>">&#9733;</label>
          </#list>
        </div>

        <label class="field-label" for="comment">Comment <span style="font-weight:400;color:#999">(optional)</span></label>
        <textarea id="comment" name="comment" maxlength="${maxComment?c}"
                  placeholder="How did the service go? Would you recommend this mechanic?">${comment!}</textarea>
        <p class="hint">Up to ${maxComment?c} characters.</p>

        <button type="submit" class="submit-btn">Post Review</button>
      </form>
    </div>
  </div>

</body>
</html>

<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%><%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%><%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:set var="title" value="Edit reservation"/>
<c:set var="heading" value="Edit"/><c:set var="accent" value="reservation"/>
<c:set var="subtitle" value="Reservation ${b.code}"/>
<c:set var="narrow" value="narrow"/>
<%@include file="/_head.jspf"%>
<ul class="rows">
  <li><span>Booking</span><strong>${b.code}</strong></li>
  <li><span>Guest</span><strong><c:out value="${b.guestName}"/></strong></li>
  <li><span>Status</span><strong><span class="st ${b.status}">${fn:replace(b.status, '_', ' ')}</span></strong></li>
  <li><span>Payment</span><strong><span class="st ${b.paymentStatus}">${fn:replace(b.paymentStatus, '_', ' ')}</span></strong></li>
  <li><span>Current total</span><strong>RM <fmt:formatNumber value="${b.total}" minFractionDigits="2"/></strong></li>
</ul>
<form method="post" action="${ctx}/staff/reservations/edit">
  <input type="hidden" name="id" value="${b.id}">
  <label>Accommodation <input type="text" value="<c:out value='${acc.name}'/>" disabled></label>
  <label>${b.daily ? 'First day' : 'Check-in date'} <input type="date" name="checkIn" id="checkIn" value="<c:out value='${empty param.checkIn ? b.checkIn : param.checkIn}'/>" required></label>
  <label>${b.daily ? 'Last day' : 'Check-out date'} (set automatically) <input type="date" id="endDate" value="${b.daily ? b.lastDay : b.checkOut}" readonly></label>
  <label>Number of guests <input type="number" name="guests" min="1" value="<c:out value='${empty param.guests ? b.guests : param.guests}'/>" required></label>
  <p class="hint">The length of stay and the total stay the same. Pick a new start date and the end date follows.</p>
  <button class="btn" type="submit">Save changes</button>
  <a class="btn ghost2" href="${ctx}/staff/reservations">Cancel</a>
</form>
<script>
(function () {
  var start = document.getElementById('checkIn'), end = document.getElementById('endDate');
  /* days between the start and end date shown, taken from the booking */
  var gap = (new Date('${b.daily ? b.lastDay : b.checkOut}') - new Date('${b.checkIn}')) / 86400000;
  function refresh() {
    if (!start.value) { end.value = ''; return; }
    var d = new Date(start.value);
    d.setUTCDate(d.getUTCDate() + gap);
    end.value = d.toISOString().slice(0, 10);
  }
  start.addEventListener('input', refresh);
  refresh();
})();
</script>
<%@include file="/_foot.jspf"%>

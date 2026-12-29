<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%><%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%><%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>  <form method="post" action="${ctx}/reservation">
    <input type="hidden" name="accId" value="${r.accId}">
    <label>Promo code (optional) <input type="text" name="promoCode" maxlength="20" value="<c:out value='${empty typedCode ? r.promoCode : typedCode}'/>"></label>
    <button class="btn ghost2" type="submit" name="action" value="promo">Apply code</button>
    <button class="btn" type="submit" name="action" value="confirm" onclick="return confirm('Please confirm that all reservation details are correct.');">Confirm reservation</button>
    <a class="btn ghost" href="${ctx}/reservation?acc=${r.accId}">Review again</a>
  </form>

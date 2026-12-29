package com.alangmanja.controller;

import com.alangmanja.dao.AccommodationDA;
import com.alangmanja.dao.CustomerDA;
import com.alangmanja.dao.ReservationDA;
import com.alangmanja.model.*;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;

/**
 * Controller class for the "Make Reservation" use case (same methods as the old
 * ReservationHandler). Invalid input throws IllegalArgumentException with a message
 * that the reservation page shows to the customer.
 */
public class ReservationHandler {
    private static final ZoneId MALAYSIA = ZoneId.of("Asia/Kuala_Lumpur");
    private static final Object SAVE_LOCK = new Object();
    private final int customerId;
    private final AccommodationDA accs = new AccommodationDA();
    private final ReservationDA reservations = new ReservationDA();

    public ReservationHandler(int customerId) { this.customerId = customerId; }

    public Customer getCustomerDetails() throws SQLException { return new CustomerDA().findById(customerId); }

    /**
     * Step 1: check the details and build the reservation summary (not saved yet).
     * For overnight stays "out" is the check-out date. For day use it is the last day used
     * (leave it empty for a single day).
     */
    public Reservation createNewReservation(int accId, String in, String out, int guests) throws SQLException {
        Accommodation acc = accs.findById(accId);
        if (acc == null) throw new IllegalArgumentException("Accommodation not found.");
        if (!acc.isAvailable()) throw new IllegalArgumentException(acc.getName() + " is not open for booking at the moment.");
        boolean daily = acc.isDaily();
        if (daily && out.isEmpty()) out = in;
        Date checkIn, checkOut;
        try {
            checkIn = Date.valueOf(in);
            checkOut = Date.valueOf(out);
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException(daily ? "Please select the date of your visit." : "Please select check-in and check-out dates.");
        }
        if (checkIn.toLocalDate().isBefore(LocalDate.now(MALAYSIA)))
            throw new IllegalArgumentException((daily ? "The visit date" : "Check-in date") + " cannot be in the past.");
        if (daily) {
            if (checkOut.before(checkIn)) throw new IllegalArgumentException("The last day cannot be before the first day.");
            checkOut = Date.valueOf(checkOut.toLocalDate().plusDays(1));   // stored as the day after the last day
        } else if (!checkOut.after(checkIn)) {
            throw new IllegalArgumentException("Check-out must be after check-in.");
        }
        if (guests < 1 || guests > acc.getCapacity()) throw new IllegalArgumentException("Guests must be between 1 and " + acc.getCapacity() + ".");
        checkAvailable(acc, checkIn, checkOut);

        Reservation r = new Reservation();
        r.setAccId(acc.getId()); r.setAccName(acc.getName()); r.setPricePerNight(acc.getPrice()); r.setPricingType(acc.getPricingType());
        r.setCheckIn(checkIn); r.setCheckOut(checkOut); r.setGuests(guests);
        r.setNights(ChronoUnit.DAYS.between(checkIn.toLocalDate(), checkOut.toLocalDate()));   // nights, or days for day use
        r.setAvailability("Confirmed Available");
        r.calculateTotal();
        return r;
    }

    /** Step 2: customer pressed "Yes, Confirm". Checks everything again against the database, then saves. */
    public Reservation confirmReservation(Reservation r) throws SQLException {
        synchronized (SAVE_LOCK) {   // two customers confirming at once cannot both get the same dates
            Reservation fresh = createNewReservation(r.getAccId(), r.getCheckIn().toString(), r.getLastDay().toString(), r.getGuests());
            if (Math.abs(fresh.getTotal() - r.getTotal()) > 0.005)
                throw new IllegalArgumentException("The price has changed since you checked. Please check availability again.");
            return reservations.create(customerId, fresh);
        }
    }

    private void checkAvailable(Accommodation acc, Date in, Date out) throws SQLException {
        if (!reservations.isAvailable(acc.getId(), in, out))
            throw new IllegalArgumentException("Sorry, " + acc.getName() + " is already booked for those dates.");
    }
}

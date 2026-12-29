package com.alangmanja.dao;

import com.alangmanja.model.Accommodation;
import com.alangmanja.util.Db;
import java.sql.SQLException;
import java.util.List;

/** Accommodation access for the customer pages (row mapping is shared with AccommodationDAO). */
public class AccommodationDA {
    /** Only the accommodations staff have left switched on. */
    public List<Accommodation> findAll() throws SQLException {
        AccommodationDAO.ensureSchema();
        return Db.list("SELECT * FROM accommodations WHERE available=TRUE ORDER BY id", AccommodationDAO::map);
    }

    public Accommodation findById(int id) throws SQLException {
        AccommodationDAO.ensureSchema();
        return Db.one("SELECT * FROM accommodations WHERE id=?", AccommodationDAO::map, id);
    }
}

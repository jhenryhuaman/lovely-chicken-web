package com.upn.lovelychickenbackend.repository;

import com.upn.lovelychickenbackend.model.Product;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface IProductRepository
        extends IGenericRepository<Product, Integer> {

    List<Product> findByCategory(
            @Param("category") String category
    );

    @Query("SELECT p FROM Product p WHERE p.available = :available")
    List<Product> findByAvailability(
            @Param("available") Boolean available
    );

    List<Product> findByNameContainingIgnoreCase(String name);

    @Query("SELECT p FROM Product p WHERE p.category = :category AND p.available = :available")
    List<Product> findByCategoryAndAvailability(
            @Param("category") String category,
            @Param("available") Boolean available
    );
}

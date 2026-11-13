package com.upn.lovelychickenbackend;

import com.upn.lovelychickenbackend.model.Product;
import com.upn.lovelychickenbackend.repository.IProductRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import javax.sql.DataSource;
import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class ProductFilterTests {
    @Autowired IProductRepository repository;
    @Autowired DataSource dataSource;

    @Test
    void namedParametersMatchBothCriteriaOnExistingSqlServerData() throws Exception {
        try (var connection = dataSource.getConnection();
             var statement = connection.createStatement();
             var result = statement.executeQuery("SELECT DB_NAME(), SERVERPROPERTY('InstanceName')")) {
            assertThat(connection.getMetaData().getDatabaseProductName()).isEqualTo("Microsoft SQL Server");
            assertThat(result.next()).isTrue();
            assertThat(result.getString(1)).isEqualToIgnoringCase("LovelyChickenDB");
            assertThat(result.getString(2)).isEqualToIgnoringCase("SQLEXPRESS");
        }
        var all = repository.findAll();
        assertThat(all).isNotEmpty();
        for (String category : all.stream().map(Product::getCategory).distinct().toList()) {
            for (boolean available : new boolean[]{true, false}) {
                var expected = all.stream()
                        .filter(p -> category.equals(p.getCategory()) && p.getAvailable() == available)
                        .map(Product::getIdProduct).toList();
                assertThat(repository.findByCategoryAndAvailability(category, available))
                        .extracting(Product::getIdProduct).containsExactlyInAnyOrderElementsOf(expected);
                assertThat(repository.findByAvailability(available))
                        .extracting(Product::getIdProduct).containsExactlyInAnyOrderElementsOf(all.stream()
                                .filter(p -> p.getAvailable() == available).map(Product::getIdProduct).toList());
            }
        }
    }
}

package com.upn.lovelychickenbackend;

import com.upn.lovelychickenbackend.controller.ProductController;
import com.upn.lovelychickenbackend.exception.GlobalExceptionHandler;
import com.upn.lovelychickenbackend.service.IProductService;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

class ProductValidationTests {
    @Test
    void unexpectedServiceFailureUsesCentralizedHandler() throws Exception {
        IProductService service = mock(IProductService.class);
        when(service.findAll()).thenThrow(new RuntimeException("Detalle interno de prueba"));
        var mvc = MockMvcBuilders.standaloneSetup(new ProductController(service))
                .setControllerAdvice(new GlobalExceptionHandler()).build();
        mvc.perform(get("/api/products"))
                .andExpect(status().isInternalServerError())
                .andExpect(jsonPath("$.status").value(500))
                .andExpect(jsonPath("$.error").value("Internal Server Error"))
                .andExpect(jsonPath("$.message").value("Ocurrió un error interno en el servidor"));
        verify(service).findAll();
    }

    @Test
    void zeroPriceIsRejectedBeforeService() throws Exception {
        IProductService service = mock(IProductService.class);
        var mvc = MockMvcBuilders.standaloneSetup(new ProductController(service))
                .setControllerAdvice(new GlobalExceptionHandler()).build();
        mvc.perform(post("/api/products").contentType(MediaType.APPLICATION_JSON).content("""
                {"name":"Pollo","description":"Producto de prueba","price":0,"category":"POLLO","available":true}
                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.price").value("El precio debe ser mayor a 0"));
        verifyNoInteractions(service);
    }
}

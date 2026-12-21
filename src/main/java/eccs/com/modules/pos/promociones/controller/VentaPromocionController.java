package eccs.com.modules.pos.promociones.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.dtos.SucursalDto;
import eccs.com.modules.pos.promociones.dto.InsertarPromocionVentaRequestDto;
import eccs.com.modules.pos.promociones.dto.UpdatePromocionImagenRequestDto;
import eccs.com.modules.pos.promociones.service.VentaPromocionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/controlventas")
@RequiredArgsConstructor
public class VentaPromocionController {

    private final VentaPromocionService ventaPromocionService;

    @PostMapping("/venta/promocion/data")
    public ResponseEntity<ResponseDto<Object>> getPromocionesDisponibles(@Valid @RequestBody SucursalDto request) {
        return ResponseEntity.ok(ventaPromocionService.getPromocionesDisponibles(request));
    }

    @PostMapping("/venta/promocion/imagen")
    public ResponseEntity<ResponseDto<Object>> updatePromocionImagen(@Valid @RequestBody UpdatePromocionImagenRequestDto request) {
        return ResponseEntity.ok(ventaPromocionService.updatePromocionImagen(request));
    }

    @PostMapping("/venta/promocion/insertar")
    public ResponseEntity<ResponseDto<Object>> insertarPromocionVentaInfo(@Valid @RequestBody InsertarPromocionVentaRequestDto request) {
        return ResponseEntity.ok(ventaPromocionService.insertarPromocionVentaInfo(request));
    }
}

package eccs.com.modules.pos.ordenproduccion.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.ordenproduccion.dto.OrdenPrecioTamanoRequestDto;
import eccs.com.modules.pos.ordenproduccion.service.OrdenProduccionPosService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/pos/ordenproduccion")
@RequiredArgsConstructor
public class OrdenProduccionPosController {

    private final OrdenProduccionPosService ordenProduccionPosService;

    @PostMapping("/tamano/precio")
    public ResponseEntity<ResponseDto<Object>> getOrdenPrecioTamano(@Valid @RequestBody OrdenPrecioTamanoRequestDto request) {
        return ResponseEntity.ok(ordenProduccionPosService.getOrdenPrecioTamano(request));
    }
}

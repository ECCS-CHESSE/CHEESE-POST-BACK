package eccs.com.modules.pos.orden.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.orden.service.OrdenService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/pos/orden")
@RequiredArgsConstructor
public class OrdenController {

    private final OrdenService ordenService;

    @PostMapping("/validar/numero/corte/{idSucursal}")
    public ResponseEntity<ResponseDto<Object>> validarNumeroOrdenCorte(@PathVariable("idSucursal") int idSucursal) {
        return ResponseEntity.ok(ordenService.getValidarNumeroOrdenCorte(idSucursal));
    }
}

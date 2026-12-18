package eccs.com.modules.pos.pagos.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.pagos.dto.AgregarVentaAlCorteRequestDto;
import eccs.com.modules.pos.pagos.dto.AuthNipDTO;
import eccs.com.modules.pos.pagos.dto.CuponValidarRequestDto;
import eccs.com.modules.pos.pagos.dto.PagoMontoRequestDto;
import eccs.com.modules.pos.pagos.dto.PagosInsertRequestDto;
import eccs.com.modules.pos.pagos.service.PagosService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/pos/pagos")
@RequiredArgsConstructor
public class PagosController {

    private final PagosService pagosService;

    @PostMapping("/nip")
    public ResponseEntity<ResponseDto<Object>> getnip(@Valid @RequestBody AuthNipDTO request) {
        return ResponseEntity.ok(pagosService.authNip(request));
    }

    @PostMapping("/data/{id_venta}")
    public ResponseEntity<ResponseDto<Object>> getDataPago(@PathVariable("id_venta") Integer id_venta) {
        return ResponseEntity.ok(pagosService.getDataPago(id_venta));
    }

    @PostMapping("/insert")
    public ResponseEntity<ResponseDto<Object>> insertPago(@Valid @RequestBody PagosInsertRequestDto request) {
        return ResponseEntity.ok(pagosService.insertPago(request));
    }

    @PostMapping("/cupon")
    public ResponseEntity<ResponseDto<Object>> validarCupon(@Valid @RequestBody CuponValidarRequestDto request) {
        return ResponseEntity.ok(pagosService.validarCupon(request));
    }

    @PostMapping("/efectivo")
    public ResponseEntity<ResponseDto<Object>> pagoEfectivo(@Valid @RequestBody PagoMontoRequestDto request) {
        return ResponseEntity.ok(pagosService.pagoEfectivo(request));
    }

    @PostMapping("/tarjeta")
    public ResponseEntity<ResponseDto<Object>> pagoTarjeta(@Valid @RequestBody PagoMontoRequestDto request) {
        return ResponseEntity.ok(pagosService.pagoTarjeta(request));
    }

    @PostMapping("/agregar-venta-corte")
    public ResponseEntity<ResponseDto<Object>> agregarVentaAlCorte(
            @Valid @RequestBody AgregarVentaAlCorteRequestDto request) {
        return ResponseEntity.ok(pagosService.agregarVentaAlCorte(request));
    }

}

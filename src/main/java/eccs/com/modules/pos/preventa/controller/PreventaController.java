package eccs.com.modules.pos.preventa.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.preventa.dto.DatosPedidoPlataformaRequestDto;
import eccs.com.modules.pos.preventa.dto.EliminarIngredientePreventaRequestDto;
import eccs.com.modules.pos.preventa.dto.FechaEntregaRequestDto;
import eccs.com.modules.pos.preventa.dto.IngredientesProduccionRequestDto;
import eccs.com.modules.pos.preventa.dto.PreventaRequestDto;
import eccs.com.modules.pos.preventa.dto.UpdateCodigoPedidoRequestDto;
import eccs.com.modules.pos.preventa.dto.UpdateFechaEntregaRequestDto;
import eccs.com.modules.pos.preventa.dto.UpdatePrecioImagenRequestDto;
import eccs.com.modules.pos.preventa.dto.UpdateProductoImagenRequestDto;
import eccs.com.modules.pos.preventa.dto.UpdateTipoVentaRequestDto;
import eccs.com.modules.pos.preventa.service.PreventaService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/sistemapos/preventa")
@RequiredArgsConstructor
public class PreventaController {

    private final PreventaService preventaService;

    @PostMapping("/precios/pizzas")
    public ResponseEntity<ResponseDto<Object>> getPreciosPizzas(@Valid @RequestBody PreventaRequestDto request) {
        return ResponseEntity.ok(preventaService.getPreciosPizzas(request));
    }

    @PostMapping("/data/ingredientes/produccion/info")
    public ResponseEntity<ResponseDto<Object>> getDataIngredientesProduccionInfo(
            @Valid @RequestBody IngredientesProduccionRequestDto request) {
        return ResponseEntity.ok(preventaService.getDataIngredientesProduccionInfo(request));
    }

    @PostMapping("/eliminar/ingrediente")
    public ResponseEntity<ResponseDto<Object>> eliminarIngredientePreventa(
            @Valid @RequestBody EliminarIngredientePreventaRequestDto request) {
        return ResponseEntity.ok(preventaService.eliminarIngredientePreventa(request));
    }

    @PostMapping("/update/tipoventa")
    public ResponseEntity<ResponseDto<Object>> updateTipoVenta(
            @Valid @RequestBody UpdateTipoVentaRequestDto request) {
        return ResponseEntity.ok(preventaService.updateTipoVenta(request));
    }

    @PostMapping("/update/producto/imagen")
    public ResponseEntity<ResponseDto<Object>> updateProductoImagen(
            @Valid @RequestBody UpdateProductoImagenRequestDto request) {
        return ResponseEntity.ok(preventaService.updateProductoImagen(request));
    }

    @PostMapping("/update/precio/imagen")
    public ResponseEntity<ResponseDto<Object>> updatePrecioImagen(
            @Valid @RequestBody UpdatePrecioImagenRequestDto request) {
        return ResponseEntity.ok(preventaService.updatePrecioImagen(request));
    }

    @PostMapping("/update/codigo/pedido")
    public ResponseEntity<ResponseDto<Object>> updateCodigoPedido(
            @Valid @RequestBody UpdateCodigoPedidoRequestDto request) {
        return ResponseEntity.ok(preventaService.updateCodigoPedido(request));
    }

    @PostMapping("/datos/pedido/plataforma")
    public ResponseEntity<ResponseDto<Object>> getDatosPedidoPlataforma(
            @Valid @RequestBody DatosPedidoPlataformaRequestDto request) {
        return ResponseEntity.ok(preventaService.getDatosPedidoPlataforma(request));
    }

    @PostMapping("/update/fecha/entrega")
    public ResponseEntity<ResponseDto<Object>> updateFechaEntrega(
            @Valid @RequestBody UpdateFechaEntregaRequestDto request) {
        return ResponseEntity.ok(preventaService.updateFechaEntrega(request));
    }

    @PostMapping("/get/fecha/entrega")
    public ResponseEntity<ResponseDto<Object>> getFechaEntrega(
            @Valid @RequestBody FechaEntregaRequestDto request) {
        return ResponseEntity.ok(preventaService.getFechaEntrega(request));
    }
}

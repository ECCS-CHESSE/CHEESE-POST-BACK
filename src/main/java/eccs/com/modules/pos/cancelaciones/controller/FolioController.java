package eccs.com.modules.pos.cancelaciones.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.cancelaciones.dto.AuthRequestDTO;
import eccs.com.modules.pos.cancelaciones.dto.CancelarRequestDTO;
import eccs.com.modules.pos.cancelaciones.dto.DataRequestDto;
import eccs.com.modules.pos.cancelaciones.dto.FolioRequestDto;
import eccs.com.modules.pos.cancelaciones.service.FolioService;
import eccs.com.modules.pos.tickets.dto.TicketsRequestDto;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController("controlventasCancelacionesController")
@RequestMapping("/pos/cancelaciones")
@RequiredArgsConstructor
public class FolioController {

    private final FolioService folioService;

    @PostMapping("/buscar")
    public ResponseEntity<ResponseDto<Object>> buscarFolio(@Valid @RequestBody FolioRequestDto request) {
        return ResponseEntity.ok(folioService.buscarFolio(request));
    }
    
    @PostMapping("/auth")
    public ResponseEntity<ResponseDto<Object>> getauth(@Valid @RequestBody AuthRequestDTO request) {
        return ResponseEntity.ok(folioService.authGerente(request));
    }

    @PostMapping("/data")
    public ResponseEntity<ResponseDto<Object>> buscardata(@Valid @RequestBody DataRequestDto request) {
        return ResponseEntity.ok(folioService.buscardata(request));
    }


    @PostMapping("/cancelar")
    public ResponseEntity<ResponseDto<Object>> getcancel(@Valid @RequestBody CancelarRequestDTO request) {
        return ResponseEntity.ok(folioService.cancelarVenta(request));
    }





}

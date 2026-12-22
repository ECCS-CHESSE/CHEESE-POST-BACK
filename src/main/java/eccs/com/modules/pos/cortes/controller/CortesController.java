package eccs.com.modules.pos.cortes.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.cortes.dto.AbrirCorteRequestDto;
import eccs.com.modules.pos.cortes.dto.CerrarCorteRequestDto;
import eccs.com.modules.pos.cortes.dto.AuthRequestDTO;
import eccs.com.modules.pos.cortes.service.CortesService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/pos/cortes")
@RequiredArgsConstructor
public class CortesController {

    private final CortesService cortesService;

    @PostMapping("/data/corte/{id}")
    public ResponseEntity<ResponseDto<Object>> corte(@PathVariable("id") int id) {
        return ResponseEntity.ok(cortesService.getDataCorte(id));
    }

    @PostMapping("/data/corte/parcial/{id}")
    public ResponseEntity<ResponseDto<Object>> corteParcial(@PathVariable("id") int id) {
        return ResponseEntity.ok(cortesService.getDataCorteParcial(id));
    }

    @PostMapping("/auth")
    public ResponseEntity<ResponseDto<Object>> getauth(@Valid @RequestBody AuthRequestDTO request) {
        return ResponseEntity.ok(cortesService.authGerente(request));
    }
   
    @PostMapping("/validar/{idSucursal}")
    public ResponseEntity<ResponseDto<Object>> validarCorteAbierto(@PathVariable("idSucursal") int idSucursal) {
        return ResponseEntity.ok(cortesService.getValidarCorteAbierto(idSucursal));
    }

    @PostMapping("/abrir")
    public ResponseEntity<ResponseDto<Object>> abrirCorte(@Valid @RequestBody AbrirCorteRequestDto request) {
        return ResponseEntity.ok(cortesService.getAbrirCorte(request));
    }
 
    @PostMapping("/cerrar")
    public ResponseEntity<ResponseDto<Object>> cerrarCorte(@Valid @RequestBody CerrarCorteRequestDto request) {
        return ResponseEntity.ok(cortesService.getCerrarCorte(request));
    }
   

}

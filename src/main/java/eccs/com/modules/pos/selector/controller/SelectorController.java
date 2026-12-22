package eccs.com.modules.pos.selector.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.selector.dto.SelectorEspecialidadesRequestDto;
import eccs.com.modules.pos.selector.service.SelectorService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/controlventas")
@RequiredArgsConstructor
public class SelectorController {

    private final SelectorService selectorService;

    @PostMapping("/selector/especialidades")
    public ResponseEntity<ResponseDto<Object>> getSelectorEspecialidades(@Valid @RequestBody SelectorEspecialidadesRequestDto request) {
        return ResponseEntity.ok(selectorService.getSelectorEspecialidades(request));
    }
}

package eccs.com.modules.pos.selector.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.selector.dto.SelectorEspecialidadesRequestDto;

public interface SelectorService {
    ResponseDto<Object> getSelectorEspecialidades(SelectorEspecialidadesRequestDto request);
}

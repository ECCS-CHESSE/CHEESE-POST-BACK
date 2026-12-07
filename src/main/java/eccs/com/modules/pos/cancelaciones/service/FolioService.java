package eccs.com.modules.pos.cancelaciones.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.cancelaciones.dto.AuthRequestDTO;
import eccs.com.modules.pos.cancelaciones.dto.CancelarRequestDTO;
import eccs.com.modules.pos.cancelaciones.dto.DataRequestDto;
import eccs.com.modules.pos.cancelaciones.dto.FolioRequestDto;

public interface FolioService {
    ResponseDto<Object> buscarFolio(FolioRequestDto request);
    ResponseDto<Object> authGerente(AuthRequestDTO request);
    ResponseDto<Object> cancelarVenta(CancelarRequestDTO request);
    ResponseDto<Object> buscardata(DataRequestDto request);
}

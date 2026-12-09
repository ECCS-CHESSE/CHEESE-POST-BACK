package eccs.com.modules.pos.pagos.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.pagos.dto.AuthNipDTO;
import eccs.com.modules.pos.pagos.dto.PagosInsertRequestDto;

public interface PagosService {

    ResponseDto<Object> authNip(AuthNipDTO request);

    ResponseDto<Object> getDataPago(Integer id_venta);

    ResponseDto<Object> insertPago(PagosInsertRequestDto request);

}

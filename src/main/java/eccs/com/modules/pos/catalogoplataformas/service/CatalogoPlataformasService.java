package eccs.com.modules.pos.catalogoplataformas.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.catalogoplataformas.dto.CatalogoPlataformasRequestDto;
import eccs.com.modules.pos.catalogoplataformas.dto.UpdateTipoPedidoImagenRequestDto;

public interface CatalogoPlataformasService {
    ResponseDto<Object> getCatalogoPlataformas(CatalogoPlataformasRequestDto request);
    ResponseDto<Object> updateTipoPedidoImagen(UpdateTipoPedidoImagenRequestDto request);
}

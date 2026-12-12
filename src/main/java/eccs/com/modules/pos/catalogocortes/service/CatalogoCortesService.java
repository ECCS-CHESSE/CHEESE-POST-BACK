package eccs.com.modules.pos.catalogocortes.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.catalogocortes.dto.CatalogoCortesRequestDto;

public interface CatalogoCortesService {
    ResponseDto<Object> getCatalogoCortes(CatalogoCortesRequestDto request);
}

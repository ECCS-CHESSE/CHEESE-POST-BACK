package eccs.com.modules.pos.imagenes.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUploadRequestDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUrlRequestDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUrlsRequestDto;

public interface ImagenesService {
    ResponseDto<Object> getUploadUrl(ImagenUploadRequestDto request);

    ResponseDto<Object> getImageUrl(ImagenUrlRequestDto request);

    ResponseDto<Object> getImageUrls(ImagenUrlsRequestDto request);
}

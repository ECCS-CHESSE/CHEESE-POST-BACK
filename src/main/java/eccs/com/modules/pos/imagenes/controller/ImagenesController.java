package eccs.com.modules.pos.imagenes.controller;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUploadRequestDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUrlRequestDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUrlsRequestDto;
import eccs.com.modules.pos.imagenes.service.ImagenesService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/pos")
@RequiredArgsConstructor
public class ImagenesController {

    private final ImagenesService imagenesService;

    @PostMapping("/imagenes/upload-url")
    public ResponseEntity<ResponseDto<Object>> getUploadUrl(@Valid @RequestBody ImagenUploadRequestDto request) {
        return ResponseEntity.ok(imagenesService.getUploadUrl(request));
    }

    @PostMapping("/imagenes/urls")
    public ResponseEntity<ResponseDto<Object>> getImageUrls(@Valid @RequestBody ImagenUrlsRequestDto request) {
        return ResponseEntity.ok(imagenesService.getImageUrls(request));
    }

    @PostMapping("/imagenes/url")
    public ResponseEntity<ResponseDto<Object>> getImageUrl(@Valid @RequestBody ImagenUrlRequestDto request) {
        return ResponseEntity.ok(imagenesService.getImageUrl(request));
    }
}

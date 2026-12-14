package eccs.com.modules.pos.imagenes.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class ImagenUploadRequestDto {

    /** Carpeta lógica dentro del bucket, ej. "productos". */
    @NotBlank
    @Pattern(regexp = "^[a-z0-9_-]{1,50}$", message = "carpeta inválida")
    private String carpeta;

    /** Debe ser image/jpeg, image/png, image/webp o image/gif. */
    @NotBlank
    private String contentType;
}


package eccs.com.modules.pos.imagenes.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class ImagenUrlRequestDto {

    /** Key del objeto en S3, ej. "productos/uuid.jpg". */
    @NotBlank
    @Pattern(regexp = "^[a-z0-9_-]{1,50}/[a-f0-9-]{36}\\.(jpg|png|webp|gif)$", message = "key inválida")
    private String key;
}

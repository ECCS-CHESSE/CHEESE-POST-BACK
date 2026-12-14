package eccs.com.modules.pos.imagenes.dto;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.util.List;

@Data
public class ImagenUrlsRequestDto {

    /** Keys de S3, ej. ["productos/uuid.webp"]. */
    @NotEmpty
    @Size(max = 200)
    private List<@Pattern(regexp = "^[a-z0-9_-]{1,50}/[a-f0-9-]{36}\\.(jpg|png|webp|gif)$", message = "key inválida") String> keys;
}

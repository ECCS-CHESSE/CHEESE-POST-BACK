package eccs.com.modules.pos.cancelaciones.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class FolioRequestDto {

    @NotNull
    private Integer folio;

    @NotNull
    private Integer id_eccs_sucursal;
}

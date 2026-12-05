package eccs.com.modules.pos.cancelaciones.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class DataRequestDto {

    @NotNull
    private Integer id_eccs_sucursal;
}

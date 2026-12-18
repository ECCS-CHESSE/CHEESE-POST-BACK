package eccs.com.auth.login.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class ValidarSucursalDto {
    @NotNull
    private Integer id_sucursal;
}

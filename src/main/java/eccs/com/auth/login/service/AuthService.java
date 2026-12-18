package eccs.com.auth.login.service;

import eccs.com.auth.login.dto.AuthRequestDto;
import eccs.com.auth.login.dto.ValidarSucursalDto;
import eccs.com.core.dtos.ResponseDto;

public interface AuthService {
    Object login(AuthRequestDto request);
    ResponseDto<Object> validarsucursal(ValidarSucursalDto request);
}

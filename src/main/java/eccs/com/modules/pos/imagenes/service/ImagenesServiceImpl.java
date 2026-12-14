package eccs.com.modules.pos.imagenes.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUploadRequestDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUrlRequestDto;
import eccs.com.modules.pos.imagenes.dto.ImagenUrlsRequestDto;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;
import software.amazon.awssdk.services.s3.presigner.model.PutObjectPresignRequest;

import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ImagenesServiceImpl implements ImagenesService {

    private static final String TITULO = "ECCS - POS - IMAGENES";

    private static final Map<String, String> EXTENSIONES = Map.of(
            "image/jpeg", "jpg",
            "image/png", "png",
            "image/webp", "webp",
            "image/gif", "gif");

    private final S3Presigner presigner;

    @Value("${aws.s3.bucket}")
    private String bucket;

    @Value("${aws.s3.upload-expiration-minutes}")
    private long uploadMinutes;

    @Value("${aws.s3.download-expiration-minutes}")
    private long downloadMinutes;

    @Override
    public ResponseDto<Object> getUploadUrl(ImagenUploadRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        response.setTitulo(TITULO);
        try {
            String extension = EXTENSIONES.get(request.getContentType());
            if (extension == null) {
                throw new IllegalArgumentException("Tipo de archivo no permitido");
            }

            String key = request.getCarpeta() + "/" + UUID.randomUUID() + "." + extension;

            PutObjectRequest putRequest = PutObjectRequest.builder()
                    .bucket(bucket)
                    .key(key)
                    .contentType(request.getContentType())
                    .build();

            String url = presigner.presignPutObject(PutObjectPresignRequest.builder()
                    .signatureDuration(Duration.ofMinutes(uploadMinutes))
                    .putObjectRequest(putRequest)
                    .build()).url().toString();

            response.setSuccess(true);
            response.setMensaje("URL DE SUBIDA GENERADA");
            response.setResponse(Map.of("key", key, "uploadUrl", url));
        } catch (Exception e) {
            response.setSuccess(false);
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> getImageUrls(ImagenUrlsRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        response.setTitulo(TITULO);
        try {
            Map<String, String> urls = new LinkedHashMap<>();
            for (String key : new LinkedHashSet<>(request.getKeys())) {
                urls.put(key, presigner.presignGetObject(GetObjectPresignRequest.builder()
                        .signatureDuration(Duration.ofMinutes(downloadMinutes))
                        .getObjectRequest(GetObjectRequest.builder().bucket(bucket).key(key).build())
                        .build()).url().toString());
            }

            response.setSuccess(true);
            response.setMensaje("CONSULTA DE MANERA EXITOSA");
            response.setResponse(urls);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> getImageUrl(ImagenUrlRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        response.setTitulo(TITULO);
        try {
            GetObjectRequest getRequest = GetObjectRequest.builder()
                    .bucket(bucket)
                    .key(request.getKey())
                    .build();

            String url = presigner.presignGetObject(GetObjectPresignRequest.builder()
                    .signatureDuration(Duration.ofMinutes(downloadMinutes))
                    .getObjectRequest(getRequest)
                    .build()).url().toString();

            response.setSuccess(true);
            response.setMensaje("CONSULTA DE MANERA EXITOSA");
            response.setResponse(Map.of("key", request.getKey(), "url", url));
        } catch (Exception e) {
            response.setSuccess(false);
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}

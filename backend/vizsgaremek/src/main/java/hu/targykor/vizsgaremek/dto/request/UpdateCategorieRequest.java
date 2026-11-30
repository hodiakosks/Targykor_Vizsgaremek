package hu.targykor.vizsgaremek.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class UpdateCategorieRequest {

    @NotBlank(message = "A kategória nevének megadása kötelező")
    @Size(max = 100, message = "A kategória neve legfeljebb 100 karakter lehet")
    private String name;

}

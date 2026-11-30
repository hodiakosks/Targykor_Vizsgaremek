package hu.targykor.vizsgaremek.controller;

import hu.targykor.vizsgaremek.dto.request.CreateCategorieRequest;
import hu.targykor.vizsgaremek.dto.request.CreateUserRequest;
import hu.targykor.vizsgaremek.dto.request.UpdateCategorieRequest;
import hu.targykor.vizsgaremek.dto.request.UpdateUserRequest;
import hu.targykor.vizsgaremek.dto.response.CategorieResponse;
import hu.targykor.vizsgaremek.dto.response.UserResponse;
import hu.targykor.vizsgaremek.model.Categorie;
import hu.targykor.vizsgaremek.service.CategorieService;
import hu.targykor.vizsgaremek.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/categorie")
@RequiredArgsConstructor
public class CategorieController {
    private final CategorieService categorieService;

    @PostMapping
    public ResponseEntity<CategorieResponse> createCategorie(@Valid @RequestBody CreateCategorieRequest request){
        CategorieResponse response=categorieService.createCategory(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping
    public ResponseEntity<List<CategorieResponse>> getAllCategories(){return ResponseEntity.ok(categorieService.getAllCategories());}

    @GetMapping("/{id}")
    public ResponseEntity<CategorieResponse> getCategoryById(@PathVariable Integer id){
        return ResponseEntity.ok(categorieService.getCategoryById(id));
    }

    @PutMapping("/{id}")
    public ResponseEntity<CategorieResponse> updateCategory(@PathVariable Integer id, @Valid @RequestBody UpdateCategorieRequest request){
        CategorieResponse response=categorieService.updateCategory(id, request);
        return ResponseEntity.ok(response);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<CategorieResponse> deleteCategory(@PathVariable Integer id){
        categorieService.softDeleteCategory(id);
        return ResponseEntity.noContent().build();
    }
    
}

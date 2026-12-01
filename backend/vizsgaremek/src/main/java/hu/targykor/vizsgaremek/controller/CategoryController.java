package hu.targykor.vizsgaremek.controller;

import hu.targykor.vizsgaremek.dto.request.CreateCategoryRequest;
import hu.targykor.vizsgaremek.dto.request.UpdateCategoryRequest;
import hu.targykor.vizsgaremek.dto.response.CategoryResponse;
import hu.targykor.vizsgaremek.service.CategoryService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/categories")
@RequiredArgsConstructor
public class CategoryController {
    private final CategoryService categoryService;

    @PostMapping
    public ResponseEntity<CategoryResponse> createCategory(@Valid @RequestBody CreateCategoryRequest request){
        CategoryResponse response= categoryService.createCategory(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping
    public ResponseEntity<List<CategoryResponse>> getAllCategory(){return ResponseEntity.ok(categoryService.getAllCategory());}

    @GetMapping("/{id}")
    public ResponseEntity<CategoryResponse> getCategoryById(@PathVariable Integer id){
        return ResponseEntity.ok(categoryService.getCategoryById(id));
    }

    @PutMapping("/{id}")
    public ResponseEntity<CategoryResponse> updateCategory(@PathVariable Integer id, @Valid @RequestBody UpdateCategoryRequest request){
        CategoryResponse response= categoryService.updateCategory(id, request);
        return ResponseEntity.ok(response);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<CategoryResponse> softDeleteCategory(@PathVariable Integer id){
        categoryService.softDeleteCategory(id);
        return ResponseEntity.noContent().build();
    }

}

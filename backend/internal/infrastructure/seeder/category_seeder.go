package seeder

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"log"

	"nepalibazzar-yorleek/internal/domain"
)

// CategorySeedData represents the JSON structure for seed data
type CategorySeedData struct {
	Version     string             `json:"version"`
	Description string             `json:"description"`
	CreatedAt   string             `json:"createdAt"`
	Categories  []CategorySeedNode `json:"categories"`
}

// CategorySeedNode represents a category in the seed data
type CategorySeedNode struct {
	Name         string             `json:"name"`
	Slug         string             `json:"slug"`
	Level        int                `json:"level"`
	DisplayOrder int                `json:"displayOrder"`
	Description  *string            `json:"description"`
	Icon         *string            `json:"icon"`
	Children     []CategorySeedNode `json:"children"`
}

// SeedDatabase loads the seed data into the database
func SeedDatabase(categoryRepo domain.CategoryRepository, seedFilePath string) error {
	// Read seed data file
	seedData, err := readSeedFile(seedFilePath)
	if err != nil {
		return fmt.Errorf("failed to read seed file: %w", err)
	}

	log.Printf("Loading %d root categories from seed data", len(seedData.Categories))

	// Insert categories
	for _, categoryNode := range seedData.Categories {
		if err := insertCategoryTree(categoryRepo, categoryNode, nil, 1); err != nil {
			return fmt.Errorf("failed to insert categories: %w", err)
		}
	}

	log.Println("✓ Seed data loaded successfully")
	return nil
}

// readSeedFile reads and parses the seed data JSON file
func readSeedFile(filePath string) (*CategorySeedData, error) {
	content, err := ioutil.ReadFile(filePath)
	if err != nil {
		return nil, err
	}

	var seedData CategorySeedData
	if err := json.Unmarshal(content, &seedData); err != nil {
		return nil, err
	}

	return &seedData, nil
}

// insertCategoryTree recursively inserts categories and their children
func insertCategoryTree(
	repo domain.CategoryRepository,
	node CategorySeedNode,
	parentID *string,
	level int,
) error {
	// Create category
	category := &domain.Category{
		Name:             node.Name,
		Slug:             node.Slug,
		Level:            level,
		DisplayOrder:     node.DisplayOrder,
		Description:      node.Description,
		IconName:         node.Icon,
		ParentCategoryID: parentID,
		IsActive:         true,
	}

	if err := repo.SaveCategory(category); err != nil {
		return fmt.Errorf("failed to create category %q: %w", node.Name, err)
	}

	log.Printf("✓ Created category: %s (Level %d)", node.Name, level)

	// Recursively insert children
	for _, childNode := range node.Children {
		if err := insertCategoryTree(repo, childNode, &category.ID, level+1); err != nil {
			return err
		}
	}

	return nil
}

// CheckSeededData verifies the seed data was inserted correctly
func CheckSeededData(repo domain.CategoryRepository) error {
	// Get the category tree
	hierarchy, err := repo.GetCategoryTree()
	if err != nil {
		return err
	}

	if len(hierarchy) == 0 {
		return fmt.Errorf("no categories found after seeding")
	}

	// Count categories
	totalCount := countHierarchyNodes(hierarchy)
	log.Printf("✓ Total categories in hierarchy: %d", totalCount)

	// Verify structure
	if err := verifyHierarchyNodes(hierarchy); err != nil {
		return err
	}

	return nil
}

// countHierarchyNodes recursively counts all categories in the hierarchy
func countHierarchyNodes(categories []*domain.CategoryHierarchyNode) int {
	count := len(categories)
	for _, cat := range categories {
		if len(cat.Children) > 0 {
			count += countHierarchyNodes(cat.Children)
		}
	}
	return count
}

// verifyHierarchyNodes verifies the category hierarchy structure
func verifyHierarchyNodes(categories []*domain.CategoryHierarchyNode) error {
	for _, cat := range categories {
		if cat.ID == "" {
			return fmt.Errorf("category has empty ID: %s", cat.Name)
		}
		if cat.Name == "" {
			return fmt.Errorf("category has empty name: %s", cat.ID)
		}
		if cat.Slug == "" {
			return fmt.Errorf("category has empty slug: %s", cat.Name)
		}

		// Recursively verify children
		if len(cat.Children) > 0 {
			if err := verifyHierarchyNodes(cat.Children); err != nil {
				return err
			}
		}
	}
	return nil
}

// PrintHierarchy prints the category hierarchy for verification
func PrintHierarchy(categories []*domain.CategoryHierarchyNode) {
	printHierarchyRecursive(categories, 0)
}

func printHierarchyRecursive(categories []*domain.CategoryHierarchyNode, indent int) {
	for _, cat := range categories {
		prefix := ""
		for i := 0; i < indent; i++ {
			prefix += "  "
		}

		status := "✓"
		if !cat.IsActive {
			status = "✗"
		}

		fmt.Printf("%s%s [L%d] %s (%s)\n",
			prefix, status, cat.Level, cat.Name, cat.Slug)

		if len(cat.Children) > 0 {
			printHierarchyRecursive(cat.Children, indent+1)
		}
	}
}

// ExportToJSON exports the current category hierarchy to JSON
func ExportToJSON(repo domain.CategoryRepository, outputPath string) error {
	hierarchy, err := repo.GetCategoryTree()
	if err != nil {
		return err
	}

	data, err := json.MarshalIndent(hierarchy, "", "  ")
	if err != nil {
		return err
	}

	if err := ioutil.WriteFile(outputPath, data, 0644); err != nil {
		return err
	}

	log.Printf("✓ Hierarchy exported to: %s", outputPath)
	return nil
}

// Example usage in main.go
/*
func init() {
	// Check if seeding flag is passed
	seedFlag := flag.Bool("seed", false, "Load seed data into the database")
	flag.Parse()

	if *seedFlag {
		db, err := sql.Open("postgres", os.Getenv("DATABASE_URL"))
		if err != nil {
			log.Fatalf("Failed to connect to database: %v", err)
		}
		defer db.Close()

		seedFilePath := "seeds/categories_seed.json"
		if err := SeedDatabase(db, seedFilePath); err != nil {
			log.Fatalf("Failed to seed database: %v", err)
		}

		ctx := context.Background()
		categoryRepo := repository.NewCategoryRepository(db)
		if err := CheckSeededData(ctx, categoryRepo); err != nil {
			log.Fatalf("Seed data verification failed: %v", err)
		}

		os.Exit(0)
	}
}
*/

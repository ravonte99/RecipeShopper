from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List, Optional, Dict
from recipe_scrapers import scrape_me
from fastapi.middleware.cors import CORSMiddleware
from openai import OpenAI
import os
from dotenv import load_dotenv
import json
import random

load_dotenv()

app = FastAPI()

# Enable CORS for iOS development
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- Models ---

class ScrapeRequest(BaseModel):
    url: str

class ScrapeResponse(BaseModel):
    title: str
    ingredients: List[str]

class GenerateListRequest(BaseModel):
    meals: List[str]
    api_key: Optional[str] = None

class GroceryItem(BaseModel):
    name: str
    category: str = "Uncategorized"

class GenerateListResponse(BaseModel):
    items: List[GroceryItem]

class PriceRequest(BaseModel):
    items: List[str]

class StorePrice(BaseModel):
    store_name: str
    total_price: float
    missed_items: List[str]

class PriceResponse(BaseModel):
    prices: List[StorePrice]

# --- Endpoints ---

@app.get("/")
def read_root():
    return {"message": "RecipeShopper Backend is running"}

@app.post("/scrape", response_model=ScrapeResponse)
def scrape_recipe(request: ScrapeRequest):
    try:
        scraper = scrape_me(request.url)
        return ScrapeResponse(
            title=scraper.title(),
            ingredients=scraper.ingredients()
        )
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@app.post("/generate-list", response_model=GenerateListResponse)
def generate_grocery_list(request: GenerateListRequest):
    api_key = request.api_key or os.getenv("OPENAI_API_KEY")
    if not api_key:
        # Return mock data if no API key for demo purposes
        return GenerateListResponse(items=[
            GroceryItem(name="Spaghetti", category="Pantry"),
            GroceryItem(name="Marinara Sauce", category="Pantry"),
            GroceryItem(name="Ground Beef", category="Meat"),
            GroceryItem(name="Parmesan Cheese", category="Dairy")
        ])
    
    client = OpenAI(api_key=api_key)
    
    prompt = f"""
    You are a helpful meal planner assistant. 
    Return ONLY a JSON object with a key 'items' containing an array of grocery items based on the meals provided.
    Each item should have a 'name' and a general 'category' (e.g., Produce, Dairy, Meat, Pantry).
    Combine similar items (e.g., 2 onions + 1 onion = 3 onions).
    
    Meals: {', '.join(request.meals)}
    """

    try:
        completion = client.chat.completions.create(
            model="gpt-3.5-turbo",
            messages=[
                {"role": "system", "content": "You are a helpful assistant that outputs JSON only."},
                {"role": "user", "content": prompt}
            ],
            response_format={ "type": "json_object" }
        )
        
        content = completion.choices[0].message.content
        data = json.loads(content)
        
        items = []
        for item in data.get("items", []):
            if isinstance(item, str):
                items.append(GroceryItem(name=item))
            elif isinstance(item, dict):
                items.append(GroceryItem(name=item.get("name", "Unknown"), category=item.get("category", "Uncategorized")))
                
        return GenerateListResponse(items=items)

    except Exception as e:
        print(f"Error generating list: {e}")
        # Fallback
        return GenerateListResponse(items=[
            GroceryItem(name="Error Generating List", category="Error")
        ])

@app.post("/prices", response_model=PriceResponse)
def get_prices(request: PriceRequest):
    # Mock pricing logic simulating 3 stores
    # specific stores requested by user prompt: Kroger, Walmart, +1 generic
    
    # Base cost calculation (randomized for demo)
    item_count = len(request.items)
    base_cost = item_count * 4.50 # avg item price
    
    stores = [
        {"name": "Kroger", "variance": 0.95}, # Slightly cheaper
        {"name": "Walmart", "variance": 0.90}, # Cheapest
        {"name": "Whole Foods", "variance": 1.30} # Expensive
    ]
    
    results = []
    for store in stores:
        # Random flux
        flux = random.uniform(0.9, 1.1)
        total = base_cost * store["variance"] * flux
        
        # Simulate missing items occasionally
        missed = []
        if random.random() > 0.8 and request.items:
            missed.append(random.choice(request.items))
            
        results.append(StorePrice(
            store_name=store["name"],
            total_price=round(total, 2),
            missed_items=missed
        ))
        
    # Sort by price
    results.sort(key=lambda x: x.total_price)
    
    return PriceResponse(prices=results)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)

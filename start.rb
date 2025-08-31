#pokemon data fetcher 
require 'httparty' #just like import from python, telling ruby we need httparty's services
require 'json'
require 'ruby2d'
box_active = false
first_time = true
output_text = nil


class Text_stuff
    attr_accessor :text, :active, :content #getter and setter shortcut in ruby
    def initialize(x, y)
        @active = false #if box is active/not active
        @content = "" #stuff that is actively typed
        @text = Text.new("", x: x, y: y, size: 25, color: "white") #text object
    end
    def append_char(char)
        @content += char #adds the typed character to content instance, which is what is actively being typed
        @text.text = @content #adds whatever u type/modify to the text object
    end
    def delete_char
        @content.chop! #chop chop
        @text.text = @content #text object updater
    end
end


set title: "Pokemon data engine", width: 920, height: 720, background: "red"
valid_poke = Text.new("Valid pokemon : ", x: 10, y: 50, size: 30)
Text.new("Welcome to the Pokemon data engine, by Brooks Dudley", x: 10, y: 10, size: 30)
Rectangle.new(x: 0, y: 450, width: 920, height: 500, color: "white")
Image.new("pokeball.png", x: 650, y: 360)
Rectangle.new(x: 300, y: 175, width: 300, height: 30, color: "green")
input_box = Text_stuff.new(300, 175)
on :mouse_down do |event|
    if event.x >= 300 && event.x <= 600 && event.y >= 175 && event.y <= 205
        input_box.active = true
        
        puts input_box.content
        puts "nice"
    end
end
#key input stuff
on :key_down do |event|
  if input_box.active
    case event.key
    when "backspace"
      input_box.delete_char
    when "space"
      input_box.append_char('') 
    when "return"
      pokemon_name = input_box.content
      input_box.active = false
      poke_url = "https://pokeapi.co/api/v2/pokemon/#{pokemon_name.downcase}"

      begin
        api_request = HTTParty.get(poke_url)
        parsed_data = api_request.parsed_response

        if api_request.code != 200
          valid_poke.text = "Valid pokemon : False. Please try again"
          input_box.active = true
        else
          types = parsed_data["types"].map { |t| t["type"]["name"] }.join(", ")

          if first_time
            valid_poke.text = "Valid pokemon : Yes"
            output_text = Text.new(
              "Ok, #{pokemon_name}'s dex number is #{parsed_data["id"]}, it's a #{types} type pokemon, height: #{parsed_data["height"]}, weight: #{parsed_data["weight"]}",
              x: 10, y: 100, size: 15
            )
            first_time = false
          else
            valid_poke.text = "Valid pokemon : Yes"
            output_text.text = "Ok, #{pokemon_name}'s dex number is #{parsed_data["id"]}, it's a #{types} type pokemon, height: #{parsed_data["height"]}, weight: #{parsed_data["weight"]}"
          end
        end
      rescue StandardError => e
        valid_poke.text = "erm, something happened, please try again."
        input_box.active = true
      end

    else
      input_box.append_char(event.key)
    end
  end
end

show

#thank you John ex https://exarhouleasjohn.medium.com/finally-a-ruby-2d-guide-edc76163adfc
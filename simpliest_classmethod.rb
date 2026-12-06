#!/usr/bin/env ruby

# frozen_string_literal: true
# Description: Определение и вывод метода класса (classmethod)
# Author:      jigick

class MyClass
    def self.my_classmethod(p1, p2)
        puts "Hello from MyClass!"
        puts "My parameters: #{p1}, #{p2}"
    end
end

MyClass.my_classmethod(1, 2)  # вызов метода класса

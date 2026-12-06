#!/usr/bin/env ruby

# frozen_string_literal: true

# Description: Инициализация экземпляров. Продвинутая организация Сотрудников с наследованием, инициализацией и "фабрикой"
# Author:      jigick

class Employee
    attr_reader :name

    def name=(name)
        if name == ""
            raise "Name can't be blank!"
        end
        @name = name
    end

    def initialize(name = "Anonymous")
        self.name = name
    end
    def print_name
        puts "Name: #{self.name}"
    end

end


class SalariedEmployee < Employee
    attr_reader :salary
    def salary=(salary)
        if salary < 0
            raise "A salary of #{salary} isn't valid!"
        end
        @salary = salary
    end

    def initialize(name = "Anonymous_salaried", salary = 0.0)
        super(name) # наследуем со ссылкой на супер-класс и единственный его атрибут name
        self.salary = salary
    end
    def print_pay_stub

        print_name # просто вызов метода, унаследованного у супер-класса
        pay_for_period = (self.salary / 365.0) * 14
        formatted_pay = format("$%.2f", pay_for_period)
        puts "Pay This Period: #{formatted_pay}"
    end

end


class HourlyEmployee < Employee
    attr_reader :hourly_wage, :hours_per_week
    def hourly_wage=(hourly_wage)
        @hourly_wage = hourly_wage
    end
    def hours_per_week=(hours_per_week)
        @hours_per_week = hours_per_week
    end

    def initialize(name = "Anonymous_hourly", hourly_wage = 0.0, hours_per_week = 0.0)
        super(name) # наследуем со ссылкой на супер-класс и единственный его атрибут name
        self.hourly_wage = hourly_wage
        self.hours_per_week = hours_per_week
    end

    def HourlyEmployee.security_guard(name) # Здесь (в дефе) вместо HourlyEmployee можно ставить self. Но мне не очень это подходит.
        HourlyEmployee.new(name, 19.25, 30)
    end
    def HourlyEmployee.cashier(name)
        HourlyEmployee.new(name, 12.75, 25)
        end
    def HourlyEmployee.janitor(name)
        HourlyEmployee.new(name, 10.50, 20)
    end
    def print_pay_stub
        print_name
        pay_for_period = (self.hourly_wage * self.hours_per_week) * 2 # two weeks
        formatted_pay = format("$%.2f", pay_for_period)
        puts "Pay This Period (HE): #{formatted_pay}"
    end
end



salaried_employee = SalariedEmployee.new
salaried_employee.name = "Jane Doe"
salaried_employee.salary = 50000
salaried_employee.print_pay_stub

puts '====================================='

hourly_employee = HourlyEmployee.new
hourly_employee.name = "Will Smith"
hourly_employee.hourly_wage = 14.97
hourly_employee.hours_per_week = 30
hourly_employee.print_pay_stub

=begin
Применяя наследование, мы реализовали начисление зарплаты для работников с почасовой оплатой,
сохранили действующую систему расчета з/платы для работников на окладе и свели к минимуму дублирование кода между 2 классами:
=end

puts '======================================='
salaried_employee = SalariedEmployee.new("Janet Jackson", 50000)
salaried_employee.print_pay_stub

puts '======================================='
hourly_employee = HourlyEmployee.new("Jaden Smith", 14.97, 30)
hourly_employee.print_pay_stub

puts '~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~'
angela = HourlyEmployee.security_guard("Angela Matthews")
elwin = HourlyEmployee.janitor("Elwin Burgess")
ivan = HourlyEmployee.cashier("Ivanushka Stokes")

angela.print_pay_stub
elwin.print_pay_stub
ivan.print_pay_stub

=begin
При наличии хорошо спроектированных методов initialize и фабричных методов (методов класса) задачи создания и настройки
новых объектов решаются максимально стройно и эффективно, согласно концепции DRY.
=end

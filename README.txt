# UART Controller Design (SystemVerilog)

## Overview
This project implements a parameterizable UART controller with TX and RX modules using SystemVerilog.

## Features
- 8-bit data transmission (8N1)
- Configurable baud rate
- FSM-based design
- Loopback verification

## Architecture
- UART_TX: Transmitter FSM
- UART_RX: Receiver FSM
- Baud Generator

## Verification
- Loopback testbench
- Multiple byte transmission

## Tools
- ModelSim / QuestaSim
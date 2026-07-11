// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract MicroCreditoColateral is ReentrancyGuard {
    
    address public owner;
    address public borrower;

    enum EstadoPrestamo { INACTIVO, ACTIVO, PAGADO, LIQUIDADO }
    EstadoPrestamo public estadoPrestamo;

    IERC20 public tokenCredito;
    uint256 public montoColateral;
    uint256 public montoCredito;
    uint256 public timestampLimite;

    event ColateralDepositado(address indexed prestatario, uint256 cantidadEth, uint256 cantidadCredito, uint256 limiteTiempo);
    event PrestamoPagado(address indexed prestatario, uint256 cantidadReembolsadaEth);
    event GarantiaLiquidada(address indexed liquidador, uint256 cantidadEthLiquidada);

    modifier onlyOwner() {
        require(msg.sender == owner, "Error: Solo el administrador puede realizar esta accion");
        _;
    }

    constructor(address _tokenCredito) {
        owner = msg.sender;
        tokenCredito = IERC20(_tokenCredito);
        estadoPrestamo = EstadoPrestamo.INACTIVO;
    }

    function depositarColateralYTomarCredito(uint256 _montoCredito, uint256 _duracionSegundos) external payable nonReentrant {
        // TODO 1
        require(estadoPrestamo == EstadoPrestamo.INACTIVO, "Error: El prestamo no esta disponible");
        // TODO 2
        require(msg.value > 0, "Error: Debe enviar Ether como colateral");
        // TODO 3
        require(_montoCredito > 0, "Error: El monto de credito debe ser mayor a 0");
        require(tokenCredito.balanceOf(address(this)) >= _montoCredito, "Error: Fondos insuficientes en el contrato");
        // TODO 4
        require(_duracionSegundos > 0, "Error: La duracion debe ser mayor a 0");

        borrower = msg.sender;
        montoColateral = msg.value;
        montoCredito = _montoCredito;
        timestampLimite = block.timestamp + _duracionSegundos;
        estadoPrestamo = EstadoPrestamo.ACTIVO;

        // TODO 5
        require(tokenCredito.transfer(msg.sender, _montoCredito), "Error: Transferencia de tokens fallida");

        emit ColateralDepositado(borrower, msg.value, _montoCredito, timestampLimite);
    }

    function pagarPrestamo() external nonReentrant {
        // TODO 6
        require(estadoPrestamo == EstadoPrestamo.ACTIVO, "Error: Prestamo no esta activo");
        // TODO 7
        require(msg.sender == borrower, "Error: Solo el prestatario puede pagar el prestamo");
        // TODO 8
        require(block.timestamp <= timestampLimite, "Error: Plazo vencido, el prestamo debe ser liquidado");
        
        estadoPrestamo = EstadoPrestamo.PAGADO;

        // TODO 9
        require(tokenCredito.transferFrom(msg.sender, address(this), montoCredito), "Error: Transferencia de retorno fallida");
        // TODO 10
        payable(borrower).transfer(montoColateral);

        emit PrestamoPagado(borrower, montoColateral);
        _resetPrestamo();
    }

    function liquidarGarantia() external onlyOwner nonReentrant {
        // TODO 11
        require(estadoPrestamo == EstadoPrestamo.ACTIVO, "Error: No hay prestamo activo para liquidar");
        // TODO 12
        require(block.timestamp > timestampLimite, "Error: El plazo aun no ha expirado");
        
        estadoPrestamo = EstadoPrestamo.LIQUIDADO;
        uint256 colateralALiquidar = montoColateral;

        // TODO 13
        payable(owner).transfer(colateralALiquidar);

        emit GarantiaLiquidada(msg.sender, colateralALiquidar);
        _resetPrestamo();
    }

    function _resetPrestamo() internal {
        borrower = address(0);
        montoColateral = 0;
        montoCredito = 0;
        timestampLimite = 0;
        estadoPrestamo = EstadoPrestamo.INACTIVO;
    }
}
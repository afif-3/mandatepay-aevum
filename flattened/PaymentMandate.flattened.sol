// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// src/PaymentMandate.sol

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @title PaymentMandate — scoped payment mandates for AI agents
/// @notice An owner deposits tUSD8 and creates a mandate pinning ONE agent address
///         to strict limits: per-payment cap, total cap, and expiry. The agent can
///         pay invoices only inside those rails. The owner can revoke instantly
///         and withdraw unspent funds. Every payment emits an on-chain audit event.
contract PaymentMandate {
    IERC20 public immutable token;
    uint256 public nextMandateId = 1;

    struct Mandate {
        address owner;
        address agent;
        uint256 perPaymentCap;
        uint256 totalCap;
        uint256 expiresAt;
        uint256 spent;
        uint256 funded; // total deposited for this mandate (accounting)
        bool active;
    }

    mapping(uint256 => Mandate) public mandates;

    event MandateCreated(uint256 indexed mandateId, address indexed owner, address indexed agent, uint256 perPaymentCap, uint256 totalCap, uint256 expiresAt);
    event MandateFunded(uint256 indexed mandateId, address indexed owner, uint256 amount);
    event PaymentExecuted(uint256 indexed mandateId, address indexed to, uint256 amount, string memo, uint256 timestamp);
    event MandateRevoked(uint256 indexed mandateId, address indexed owner, uint256 timestamp);
    event Withdrawn(uint256 indexed mandateId, address indexed owner, uint256 amount);

    error NotOwner();
    error NotAgent();
    error MandateNotActive();
    error MandateExpired();
    error ZeroAddress();
    error ZeroAmount();
    error PerPaymentCapExceeded(uint256 amount, uint256 cap);
    error TotalCapExceeded(uint256 spent, uint256 amount, uint256 cap);
    error InsufficientMandateBalance(uint256 available, uint256 amount);
    error ExpiryInPast();
    error TransferFailed();

    constructor(address _token) {
        if (_token == address(0)) revert ZeroAddress();
        token = IERC20(_token);
    }

    /// @notice Create a mandate. Does not move funds — call fund() after approving.
    function createMandate(address agent, uint256 perPaymentCap, uint256 totalCap, uint256 expiresAt) external returns (uint256 mandateId) {
        if (agent == address(0)) revert ZeroAddress();
        if (perPaymentCap == 0 || totalCap == 0) revert ZeroAmount();
        if (perPaymentCap > totalCap) revert PerPaymentCapExceeded(perPaymentCap, totalCap);
        if (expiresAt <= block.timestamp) revert ExpiryInPast();
        mandateId = nextMandateId++;
        mandates[mandateId] = Mandate({owner: msg.sender, agent: agent, perPaymentCap: perPaymentCap, totalCap: totalCap, expiresAt: expiresAt, spent: 0, funded: 0, active: true});
        emit MandateCreated(mandateId, msg.sender, agent, perPaymentCap, totalCap, expiresAt);
    }

    /// @notice Owner deposits tUSD8 into a mandate (requires prior ERC20 approve).
    function fund(uint256 mandateId, uint256 amount) external {
        Mandate storage m = mandates[mandateId];
        if (msg.sender != m.owner) revert NotOwner();
        if (!m.active) revert MandateNotActive();
        if (amount == 0) revert ZeroAmount();
        m.funded += amount;
        if (!token.transferFrom(msg.sender, address(this), amount)) revert TransferFailed();
        emit MandateFunded(mandateId, msg.sender, amount);
    }

    /// @notice Agent pays an invoice, strictly inside the mandate rails.
    function pay(uint256 mandateId, address to, uint256 amount, string calldata memo) external {
        Mandate storage m = mandates[mandateId];
        if (msg.sender != m.agent) revert NotAgent();
        if (!m.active) revert MandateNotActive();
        if (block.timestamp > m.expiresAt) revert MandateExpired();
        if (to == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();
        if (amount > m.perPaymentCap) revert PerPaymentCapExceeded(amount, m.perPaymentCap);
        if (m.spent + amount > m.totalCap) revert TotalCapExceeded(m.spent, amount, m.totalCap);
        uint256 available = m.funded - m.spent;
        // withdrawals reduce funded; available for future payments = funded - spent - withdrawn is tracked via funded netting in withdraw()
        if (amount > available) revert InsufficientMandateBalance(available, amount);
        m.spent += amount;
        if (!token.transfer(to, amount)) revert TransferFailed();
        emit PaymentExecuted(mandateId, to, amount, memo, block.timestamp);
    }

    /// @notice Owner revokes instantly. Agent can no longer pay. Idempotent-safe: reverts if already inactive.
    function revoke(uint256 mandateId) external {
        Mandate storage m = mandates[mandateId];
        if (msg.sender != m.owner) revert NotOwner();
        if (!m.active) revert MandateNotActive();
        m.active = false;
        emit MandateRevoked(mandateId, msg.sender, block.timestamp);
    }

    /// @notice Owner withdraws unspent funds. Allowed at any time by the owner;
    ///         withdrawing reduces the mandate's available balance (funded), so an
    ///         active agent can never spend withdrawn funds. Documented rule:
    ///         available = funded - spent, and withdraw is capped at that amount.
    function withdraw(uint256 mandateId, uint256 amount) external {
        Mandate storage m = mandates[mandateId];
        if (msg.sender != m.owner) revert NotOwner();
        if (amount == 0) revert ZeroAmount();
        uint256 available = m.funded - m.spent;
        if (amount > available) revert InsufficientMandateBalance(available, amount);
        m.funded -= amount;
        if (!token.transfer(msg.sender, amount)) revert TransferFailed();
        emit Withdrawn(mandateId, msg.sender, amount);
    }

    function getMandate(uint256 mandateId) external view returns (Mandate memory) {
        return mandates[mandateId];
    }

    function availableOf(uint256 mandateId) external view returns (uint256) {
        Mandate storage m = mandates[mandateId];
        return m.funded - m.spent;
    }
}


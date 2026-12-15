enum ControlSignal {
  // ? Halt
  hlt('HLT'),

  // ? Memory Address Register In
  mi('MI'),

  // ? RAM In
  ri('RI'),

  // ? RAM Out
  ro('RO'),

  // ? Instruction Register Out (lower 4 bits)
  io('IO'),

  // ? Instruction Register In
  ii('II'),

  // ? A Register In
  ai('AI'),

  // ? A Register Out
  ao('AO'),

  // ? B Register In
  bi('BI'),

  // ? Sum Out (ALU output)
  so('SO'),

  // ? Subtract mode
  su('SU'),

  // ? Output Register In
  oi('OI'),

  // ? Program Counter Enable
  ce('CE'),

  // ? Program Counter Out
  co('CO'),

  // ? Jump (load Program Counter)
  j('J'),

  // ? Flags In
  fi('FI'),

  // Extended mode only, from here on.

  // ? B Register Out
  bo('BO'),

  // ? Stack Pointer Out
  spo('SPO'),

  // ? Stack Pointer increment
  spInc('SP+'),

  // ? Stack Pointer decrement
  spDec('SP-'),

  // ? ALU function: AND
  an('AN'),

  // ? ALU function: OR
  or('OR'),

  // ? ALU function: XOR
  xr('XR'),

  // ? ALU function: shift A left
  sl('SL'),

  // ? ALU function: shift A right
  sr('SR'),

  // ? Port register In: selects the I/O port
  pi('PI'),

  // ? Device In: the device at the selected port reads the bus
  di('DI'),

  // ? Device Out: the device at the selected port drives the bus
  dout('DO'),

  // ? Timer Out: the timer's count drives the bus
  to('TO'),

  // ? Timer In: the timer loads the bus and clears its request
  ti('TI'),

  // Interrupts only, from here on.

  // ? Flags Out: the flags byte (C, Z, I) drives the bus
  fo('FO'),

  // ? Flags from Bus: the flags byte loads the bus
  fb('FB'),

  // ? Vector Out: the address of the interrupt handler drives the bus
  vo('VO'),

  // ? Interrupts Enable: I = 1
  ie('IE'),

  // ? Interrupts Disable: I = 0
  id('ID');

  final String mnemonic;
  const ControlSignal(this.mnemonic);
}

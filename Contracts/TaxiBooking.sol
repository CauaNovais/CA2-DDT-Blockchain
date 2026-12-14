
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TaxiBooking {

    // Information about each taxi booking
    struct Booking {
        uint256 bookingId;
        address passenger;
        address driver;
        string pickupLocation;
        string destination;
        uint256 fare;
        bool isPaid;
        bool isCompleted;
    }

    // Store all bookings using their booking ID
    mapping(uint256 => Booking) public bookings;

    // Keep track of the next booking ID
    uint256 public nextBookingId = 1;

    // Passenger creates a new taxi booking
    function createBooking(
        string memory _pickupLocation,
        string memory _destination,
        uint256 _fare
    ) public {

        require(bytes(_pickupLocation).length > 0, "Pickup location required");
        require(bytes(_destination).length > 0, "Destination required");
        require(_fare > 0, "Fare must be greater than zero");

        bookings[nextBookingId] = Booking({
            bookingId: nextBookingId,
            passenger: msg.sender,
            driver: address(0),
            pickupLocation: _pickupLocation,
            destination: _destination,
            fare: _fare,
            isPaid: false,
            isCompleted: false
        });

        nextBookingId++;
    }

    // Driver accepts an existing taxi booking
    function acceptBooking(uint256 _bookingId) public {

        require(_bookingId > 0 && _bookingId < nextBookingId,
            "Booking does not exist");

        Booking storage booking = bookings[_bookingId];

        require(booking.driver == address(0),
            "Booking already accepted");

        require(msg.sender != booking.passenger,
            "Passenger cannot be the driver");

        booking.driver = msg.sender;
        
    }

    // Passenger pays the taxi fare
function payFare(uint256 _bookingId) public payable {

    require(_bookingId > 0 && _bookingId < nextBookingId,
        "Booking does not exist");

    Booking storage booking = bookings[_bookingId];

    require(msg.sender == booking.passenger,
        "Only passenger can pay");

    require(booking.driver != address(0),
        "No driver assigned");

    require(!booking.isPaid,
        "Fare already paid");

    require(msg.value == booking.fare,
        "Incorrect payment amount");

    booking.isPaid = true;
}

// Driver completes the journey and receives payment
function completeBooking(uint256 _bookingId) public {

    require(_bookingId > 0 && _bookingId < nextBookingId,
        "Booking does not exist");

    Booking storage booking = bookings[_bookingId];

    require(msg.sender == booking.driver,
        "Only driver can complete journey");

    require(booking.isPaid,
        "Passenger has not paid");

    require(!booking.isCompleted,
        "Journey already completed");

    booking.isCompleted = true;

    (bool success, ) = payable(booking.driver).call{value: booking.fare}("");
    require(success, "Payment transfer failed");
}

}
